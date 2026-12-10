import 'dart:math' as math;

import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/recording/domain/recorder_state.dart';
import 'package:pedali/features/recording/widgets/gps_status.dart';
import 'package:pedali/features/recording/widgets/mini_stat.dart';
import 'package:pedali/features/recording/widgets/recording_controls.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RecordingPanel extends StatelessWidget {
  const RecordingPanel({
    super.key,
    required this.sheetController,
    required this.state,
    required this.units,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  final DraggableScrollableController sheetController;
  final RecorderState state;
  final UnitSystem units;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  static const sheetInitial = 0.30;
  static const sheetMax = 0.5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;

    final speed = state.currentSpeedMps;

    // Collapsed keeps the handle, the speed and the buttons clear of the
    // system gesture area at any text size.
    final media = MediaQuery.of(context);
    final speedRow = math.max(48.0, media.textScaler.scale(52));
    final sheetMin =
        ((28 + speedRow + KoloSpace.sm + media.padding.bottom) /
                media.size.height)
            .clamp(0.1, 0.25);

    // No wider than other content on tablets; phones have no gutter.
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: koloGutter(media.size.width)),
      child: DraggableScrollableSheet(
        controller: sheetController,
        initialChildSize: sheetInitial,
        minChildSize: sheetMin,
        maxChildSize: sheetMax,
        snap: true,
        snapSizes: [sheetMin, sheetInitial],
        builder: (context, scrollController) {
          return Material(
            color: cs.surfaceContainerHigh,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: KoloRadius.container.topLeft,
              ),
            ),
            // Padding outside the list keeps the next row from peeking into the
            // gesture area while the panel is collapsed.
            child: Padding(
              padding: EdgeInsets.only(bottom: media.padding.bottom),
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.fromLTRB(
                  KoloSpace.lg,
                  KoloSpace.sm,
                  KoloSpace.lg,
                  KoloSpace.md,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: KoloSpace.md),
                      decoration: BoxDecoration(
                        color: cs.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text.rich(
                            TextSpan(
                              text: speed == null
                                  ? '--'
                                  : units.speedValue(speed),
                              style: theme.textTheme.displayMedium,
                              children: [
                                TextSpan(
                                  text: '\u00a0${units.speedUnit(t)}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                      RecordingControls(
                        status: state.status,
                        onPause: onPause,
                        onResume: onResume,
                        onStop: onStop,
                      ),
                    ],
                  ),
                  const SizedBox(height: KoloSpace.md),
                  MergeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          units.formatDistance(state.distanceMeters, t),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontFeatures: koloTabularFigures,
                          ),
                        ),
                        Text(
                          t.distance,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: KoloSpace.md),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: KoloSpace.md,
                    runSpacing: KoloSpace.sm,
                    children: [
                      MiniStat(
                        label: t.movingTime,
                        value: formatDuration(state.movingTime, t),
                      ),
                      MiniStat(
                        label: t.elapsedTime,
                        value: formatDuration(state.elapsedTime, t),
                      ),
                      MiniStat(
                        label: t.averageSpeedShort,
                        value: units.formatSpeed(state.avgSpeedMps, t),
                      ),
                      MiniStat(
                        label: t.maximumShort,
                        value: units.formatSpeed(state.maxSpeedMps, t),
                      ),
                    ],
                  ),
                  const SizedBox(height: KoloSpace.md),
                  GpsStatus(
                    isAutoPaused: state.status == RecorderStatus.autoPaused,
                    accuracy: state.gpsAccuracy,
                    locationError: state.locationError,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
