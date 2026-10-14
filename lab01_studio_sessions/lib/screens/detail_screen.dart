import 'dart:async';

import 'package:flutter/material.dart';

import '../models/countdown.dart';
import '../models/session.dart';
import '../routes.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';

enum _MenuAction { edit, delete }

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.args});

  final DetailArgs args;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Session _session = widget.args.session;
  DateTime _now = DateTime.now();
  Timer? _timer;

  String get _me => widget.args.profile.name.trim();
  bool get _joined => _me.isNotEmpty && _session.contains(_me);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Show the change here and send it up to the shell.
  void _update(Session session) {
    setState(() => _session = session);
    widget.args.onChanged(session);
  }

  Future<bool> _confirm(String title, String message, String action) async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return answer == true;
  }

  Future<void> _join() async {
    if (_me.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Add your name in Profile first'),
          action: SnackBarAction(
            label: 'Profile',
            onPressed: widget.args.onShowProfile,
          ),
        ),
      );
      return;
    }
    final ok = await _confirm(
      'Join this session?',
      'You take one of ${_session.free} free slots.',
      'Join',
    );
    if (!ok || !mounted) return;
    _update(_session.join(_me));
  }

  void _leave() => _update(_session.leave(_me));

  Future<void> _edit() async {
    final edited = await Navigator.of(
      context,
    ).pushNamed<Session>(Routes.form, arguments: FormArgs(session: _session));
    if (edited == null || !mounted) return; // backed out, or we are gone
    _update(edited);
  }

  Future<void> _delete() async {
    final ok = await _confirm(
      'Delete this session?',
      '"${_session.title}" will be removed for everyone.',
      'Delete',
    );
    if (!ok || !mounted) return;
    widget.args.onDeleted(_session);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final closed = _session.isFull || _session.isPast;
    // The primary action: Leave when you are on the list, disabled
    // (onPressed: null) when there is no slot left or it is over.
    final (String label, VoidCallback? action) = switch ((_joined, closed)) {
      (true, _) => ('Leave', _leave),
      (false, true) => (_session.isPast ? 'Over' : 'Full', null),
      (false, false) => ('Join', _join),
    };

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_session.title, overflow: TextOverflow.ellipsis),
          actions: [
            PopupMenuButton<_MenuAction>(
              onSelected: (choice) => switch (choice) {
                _MenuAction.edit => _edit(),
                _MenuAction.delete => _delete(),
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: _MenuAction.edit, child: Text('Edit')),
                PopupMenuItem(value: _MenuAction.delete, child: Text('Delete')),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            _Header(session: _session, countdown: _session.countdownAt(_now)),
            TabBar(
              tabs: [
                const Tab(text: 'About'),
                Tab(text: 'Producers (${_session.count})'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _AboutTab(session: _session, now: _now),
                  _ProducersTab(session: _session, me: _me),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(onPressed: action, child: Text(label)),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.session, required this.countdown});

  final Session session;
  final Countdown countdown;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 160,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/studio.png', fit: BoxFit.cover),
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: session.stage.color(scheme),
              foregroundColor: scheme.onSurface,
              child: Icon(session.stage.icon, size: 32),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Chip(
              avatar: Icon(session.stage.icon),
              label: Text(session.stage.label),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Chip(label: Text(describeCountdown(countdown))),
          ),
        ],
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.session, required this.now});

  final Session session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final (:taken, :free) = session.places;
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.event),
          title: Text(formatDateTime(session.startsAt)),
          subtitle: Text(describeCountdown(session.countdownAt(now))),
        ),
        ListTile(
          leading: Icon(session.remote ? Icons.link : Icons.place_outlined),
          title: Text(session.location),
          subtitle: Text(session.remote ? 'Remote session' : 'In the studio'),
        ),
        ListTile(
          leading: const Icon(Icons.group_outlined),
          title: Text('$taken of ${session.slots} slots taken'),
          subtitle: Text(free > 0 ? '$free free' : 'Full'),
        ),
        if (session.brief case final brief?)
          ListTile(leading: const Icon(Icons.notes), title: Text(brief)),
      ],
    );
  }
}

class _ProducersTab extends StatelessWidget {
  const _ProducersTab({required this.session, required this.me});

  final Session session;
  final String me;

  @override
  Widget build(BuildContext context) {
    if (session.producers.isEmpty) {
      return const EmptyState(
        icon: Icons.group_off_outlined,
        message: 'Nobody has joined this session yet',
      );
    }
    return ListView(
      children: [
        for (final name in session.producers)
          if (me.isNotEmpty && name.toLowerCase() == me.toLowerCase())
            ListTile(
              selected: true,
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(
                'You',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          else
            ListTile(
              leading: CircleAvatar(child: Text(name.characters.first)),
              title: Text(name),
            ),
      ],
    );
  }
}
