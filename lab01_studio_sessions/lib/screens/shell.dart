import 'package:flutter/material.dart';

import '../data/seed.dart';
import '../models/profile.dart';
import '../models/session.dart';
import '../routes.dart';
import 'favourites_tab.dart';
import 'list_tab.dart';
import 'profile_tab.dart';

/// The screen with the NavigationBar. It owns the app's data: the sessions
/// and the profile. Tabs and pushed screens get them as parameters and send
/// changes back through the callbacks below.
class ShellScreen extends StatefulWidget {
  const ShellScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  static const _titles = ['Sessions', 'Favourites', 'Profile'];

  List<Session> _sessions = seedSessions();
  Profile _profile = const Profile.empty();
  int _tab = 0;

  // ---- callbacks the tabs and pushed screens call ----

  void _replace(Session updated) => setState(
    () => _sessions = [
      for (final s in _sessions) s.id == updated.id ? updated : s,
    ],
  );

  void _remove(Session gone) => setState(
    () => _sessions = _sessions.where((s) => s.id != gone.id).toList(),
  );

  void _toggleFavourite(Session s) =>
      _replace(s.copyWith(favourite: !s.favourite));

  void _setProfile(Profile profile) => setState(() => _profile = profile);

  void _selectTab(int index) => setState(() => _tab = index);

  /// Asked for by the detail screen's SnackBar: close what is pushed, then
  /// switch tabs. Navigation stays outside setState.
  void _showProfile() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _selectTab(2);
  }

  void _open(Session session) => Navigator.of(context).pushNamed(
    Routes.detail,
    arguments: DetailArgs(
      session: session,
      profile: _profile,
      onChanged: _replace,
      onDeleted: _remove,
      onShowProfile: _showProfile,
    ),
  );

  Future<void> _create() async {
    final created = await Navigator.of(context)
        .pushNamed<Session>(Routes.form, arguments: const FormArgs());
    if (created == null || !mounted) return; // backed out, or we are gone
    setState(() => _sessions = [..._sessions, created]);
  }

  // ---- drawer ----

  void _about() {
    Navigator.of(context).pop(); // close the drawer
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Studio Sessions'),
        content: const Text(
          'Split a track into sessions - songwriting, beats, recording, '
          'mixing, mastering - and let producers join the ones they want. '
          'Lab 1, Mobile Development.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _reset() async {
    Navigator.of(context).pop(); // close the drawer
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset data?'),
        content: const Text(
          'Restores the twelve seed sessions and clears your profile.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _sessions = seedSessions();
      _profile = const Profile.empty();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tab])),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.graphic_eq, color: theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text('Studio Sessions', style: theme.textTheme.titleLarge),
                  Text(
                    'One track, many hands',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About'),
              onTap: _about,
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: const Text('Reset data'),
              onTap: _reset,
            ),
          ],
        ),
      ),
      // IndexedStack keeps every tab alive, so the search text and chips
      // survive a tab switch.
      body: IndexedStack(
        index: _tab,
        children: [
          ListTab(
            sessions: _sessions,
            onOpen: _open,
            onFavourite: _toggleFavourite,
          ),
          FavouritesTab(
            sessions: _sessions,
            onOpen: _open,
            onFavourite: _toggleFavourite,
            onBrowse: () => _selectTab(0),
          ),
          ProfileTab(
            profile: _profile,
            sessions: _sessions,
            themeMode: widget.themeMode,
            onProfileChanged: _setProfile,
            onThemeModeChanged: widget.onThemeModeChanged,
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: const Text('New session'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.queue_music_outlined),
            selectedIcon: Icon(Icons.queue_music),
            label: 'Sessions',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_border),
            selectedIcon: Icon(Icons.star),
            label: 'Favourites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
