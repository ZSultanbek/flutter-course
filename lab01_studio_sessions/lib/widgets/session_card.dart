import 'package:flutter/material.dart';

import '../models/session.dart';
import '../utils/format.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.onTap,
    required this.onFavourite,
  });

  final Session session;
  final VoidCallback onTap;
  final VoidCallback onFavourite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SessionAvatar(session: session),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      session.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDateTime(session.startsAt),
                      style: theme.textTheme.bodySmall,
                    ),
                    Row(
                      children: [
                        Icon(
                          session.remote ? Icons.link : Icons.place_outlined,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            session.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: session.favourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: onFavourite,
                icon: Icon(
                  session.favourite ? Icons.star : Icons.star_border,
                  color: session.favourite ? theme.colorScheme.primary : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The stage icon with a badge hanging off its bottom edge:
/// "FULL", "N left" when five or fewer remain, nothing otherwise.
class SessionAvatar extends StatelessWidget {
  const SessionAvatar({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: session.stage.color(scheme),
          foregroundColor: scheme.onSurface,
          child: Icon(session.stage.icon),
        ),
        if (session.isFull)
          _Badge('FULL', scheme.error, scheme.onError)
        else if (session.free <= 5)
          _Badge('${session.free} left', scheme.tertiary, scheme.onTertiary),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.background, this.foreground);

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      left: -8,
      right: -8,
      bottom: -8,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.surface, width: 1.5),
          ),
          child: Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
