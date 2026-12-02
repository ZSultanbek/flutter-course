import 'package:flutter/material.dart';

/// Nobody matches the search or the stage filter.
class EmptyLineupView extends StatelessWidget {
  const EmptyLineupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.music_off, size: 48),
          const SizedBox(height: 12),
          Text(
            'Nobody plays here',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text('Try another stage or clear the search.'),
        ],
      ),
    );
  }
}
