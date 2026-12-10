import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

/// Equal columns of a value over its label.
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.stats, this.large = false});

  final List<(String value, String label)> stats;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle =
        (large ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium)
            ?.copyWith(fontFeatures: koloTabularFigures);
    // Fixed, so a value scaled down to fit leaves its label in line.
    final valueHeight =
        MediaQuery.textScalerOf(context).scale(valueStyle!.fontSize!) *
        valueStyle.height!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (value, label) in stats)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: KoloSpace.xs),
              child: MergeSemantics(
                child: Column(
                  children: [
                    SizedBox(
                      height: valueHeight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(value, style: valueStyle),
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
