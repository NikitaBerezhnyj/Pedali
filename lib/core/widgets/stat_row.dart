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
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(value, style: valueStyle),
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
