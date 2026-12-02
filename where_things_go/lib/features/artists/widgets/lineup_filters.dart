import 'package:backstage/features/artists/festival_stage.dart';
import 'package:flutter/material.dart';

/// The search field and one chip per stage.
class LineupFilters extends StatelessWidget {
  const LineupFilters({
    super.key,
    required this.stage,
    required this.onStage,
    required this.onSearch,
  });

  final FestivalStage? stage;
  final ValueChanged<FestivalStage?> onStage;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: onSearch,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Artist or city',
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All stages'),
                selected: stage == null,
                onSelected: (_) => onStage(null),
              ),
              for (final s in FestivalStage.values)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(s.label),
                    selected: stage == s,
                    onSelected: (_) => onStage(s),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
