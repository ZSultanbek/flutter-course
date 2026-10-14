import 'package:flutter/material.dart';

import '../models/session.dart';
import 'session_card.dart';

/// A list on phones, a grid from 600 px. LayoutBuilder asks how much room
/// this widget got, not how big the screen is.
class SessionCollection extends StatelessWidget {
  const SessionCollection({
    super.key,
    required this.sessions,
    required this.onOpen,
    required this.onFavourite,
  });

  final List<Session> sessions;
  final ValueChanged<Session> onOpen;
  final ValueChanged<Session> onFavourite;

  Widget _card(Session s) => SessionCard(
    session: s,
    onTap: () => onOpen(s),
    onFavourite: () => onFavourite(s),
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 140,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: sessions.length,
            itemBuilder: (context, i) => _card(sessions[i]),
          );
        }
        return ListView.separated(
          // Bottom padding keeps the last card clear of the FAB.
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          itemCount: sessions.length,
          separatorBuilder: (context, i) => const SizedBox(height: 4),
          itemBuilder: (context, i) => _card(sessions[i]),
        );
      },
    );
  }
}
