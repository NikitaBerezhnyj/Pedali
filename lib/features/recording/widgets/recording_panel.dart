import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/core/widgets/stat_row.dart';
import 'package:pedali/features/recording/domain/recorder_state.dart';
import 'package:pedali/features/recording/widgets/recording_controls.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RecordingPanel extends StatelessWidget {
  const RecordingPanel({
    super.key,
    required this.state,
    required this.units,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  final RecorderState state;
  final UnitSystem units;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;

    final speed = state.currentSpeedMps;
    final message = state.message;

    return Material(
      color: cs.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(KoloSpace.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Large text scrolls the numbers; the controls never leave.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      MergeSemantics(
                        child: Column(
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                units.speedValue(speed ?? 0),
                                style: theme.textTheme.displayLarge,
                              ),
                            ),
                            Text(
                              units.speedUnit(t),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: KoloSpace.md),
                      StatRow(
                        large: true,
                        stats: [
                          (
                            units.formatDistance(state.distanceMeters, t),
                            t.distance,
                          ),
                          (formatDuration(state.movingTime, t), t.movingTime),
                        ],
                      ),
                      const SizedBox(height: KoloSpace.sm),
                      StatRow(
                        stats: [
                          (
                            units.formatSpeed(state.avgSpeedMps, t),
                            t.averageSpeedShort,
                          ),
                          (
                            units.formatSpeed(state.maxSpeedMps, t),
                            t.maximumShort,
                          ),
                          (formatDuration(state.elapsedTime, t), t.elapsedTime),
                        ],
                      ),
                      if (message != null) ...[
                        const SizedBox(height: KoloSpace.sm),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: KoloSpace.md),
              RecordingControls(
                status: state.status,
                onPause: onPause,
                onResume: onResume,
                onStop: onStop,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
