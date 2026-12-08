import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

class RideSummaryHeader extends StatelessWidget {
  const RideSummaryHeader({
    super.key,
    required this.distance,
    required this.startedAt,
  });

  final String distance;
  final String startedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(KoloSpace.lg),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  distance,
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(height: KoloSpace.xs),
              Text(
                startedAt,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
