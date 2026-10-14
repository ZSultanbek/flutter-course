import 'package:flutter/material.dart';

import '../models/session.dart';
import '../widgets/empty_state.dart';
import '../widgets/session_collection.dart';

/// Tab 2. Nothing to remember here, so it is stateless.
class FavouritesTab extends StatelessWidget {
  const FavouritesTab({
    super.key,
    required this.sessions,
    required this.onOpen,
    required this.onFavourite,
    required this.onBrowse,
  });

  final List<Session> sessions;
  final ValueChanged<Session> onOpen;
  final ValueChanged<Session> onFavourite;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final favourites = sessions.where((s) => s.favourite).toList()
      ..sort(Session.byDatePastLast);
    if (favourites.isEmpty) {
      return EmptyState(
        icon: Icons.star_border,
        message: 'No favourites yet. Tap the star on a session.',
        actionLabel: 'Browse sessions',
        onAction: onBrowse,
      );
    }
    return SessionCollection(
      sessions: favourites,
      onOpen: onOpen,
      onFavourite: onFavourite,
    );
  }
}
