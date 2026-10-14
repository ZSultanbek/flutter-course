import 'package:flutter/material.dart';

import '../models/session.dart';
import '../widgets/empty_state.dart';
import '../widgets/session_collection.dart';

/// Tab 1. The sessions come from the shell; only the search text and the
/// chips (how this tab looks at them) live here.
class ListTab extends StatefulWidget {
  const ListTab({
    super.key,
    required this.sessions,
    required this.onOpen,
    required this.onFavourite,
  });

  final List<Session> sessions;
  final ValueChanged<Session> onOpen;
  final ValueChanged<Session> onFavourite;

  @override
  State<ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<ListTab> {
  final _search = TextEditingController();
  String _query = '';
  Stage? _stage; // null means "All"
  bool _showPast = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Session> get _visible {
    final query = _query.trim().toLowerCase();
    return widget.sessions
        .where((s) => _stage == null || s.stage == _stage)
        .where((s) => _showPast || !s.isPast)
        .where((s) => s.title.toLowerCase().contains(query))
        .toList() // a new list, so sorting never touches the shell's state
      ..sort(Session.byDatePastLast);
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Search sessions',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    ),
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Past'),
                selected: _showPast,
                onSelected: (value) => setState(() => _showPast = value),
              ),
              const SizedBox(width: 16),
              ChoiceChip(
                label: const Text('All'),
                selected: _stage == null,
                onSelected: (_) => setState(() => _stage = null),
              ),
              for (final stage in Stage.values) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: Icon(stage.icon),
                  label: Text(stage.label),
                  selected: _stage == stage,
                  onSelected: (_) => setState(() => _stage = stage),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? EmptyState(
                  icon: Icons.search_off,
                  message: 'No sessions match',
                  actionLabel: _query.isEmpty ? null : 'Clear search',
                  onAction: _clearSearch,
                )
              : SessionCollection(
                  sessions: visible,
                  onOpen: widget.onOpen,
                  onFavourite: widget.onFavourite,
                ),
        ),
      ],
    );
  }
}
