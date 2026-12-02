import 'package:flutter/material.dart';

/// "Tonight's lineup · 3 of 10 acts".
class LineupHeader extends StatelessWidget {
  const LineupHeader({super.key, required this.shown, required this.total});

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Expanded(child: Text('Tonight’s lineup', style: text.headlineSmall)),
          Text('$shown of $total acts', style: text.labelLarge),
        ],
      ),
    );
  }
}
