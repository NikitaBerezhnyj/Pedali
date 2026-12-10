import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/core/widgets/stat_row.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

/// The distance, three numbers worth comparing, and the rest in one quiet line.
class RideSummaryCard extends ConsumerWidget {
  const RideSummaryCard({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final climbed = ride.elevationGainMeters > 0;
    final maxSpeed = units.formatSpeed(ride.maxSpeedMps, t);
    final totalTime = formatDuration(
      Duration(milliseconds: ride.elapsedTimeMs),
      t,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(KoloSpace.md),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                units.formatDistance(ride.distanceMeters, t),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            Text(
              '${formatRideDay(ride.startedAt, locale: t.localeName)} · '
              '${formatTime(ride.startedAt, locale: t.localeName)}',
              textAlign: TextAlign.center,
              style: muted,
            ),
            const SizedBox(height: KoloSpace.md),
            StatRow(
              stats: [
                (
                  formatDuration(Duration(milliseconds: ride.movingTimeMs), t),
                  t.movingTime,
                ),
                (units.formatSpeed(ride.avgSpeedMps, t), t.averageSpeed),
                if (climbed)
                  (
                    units.formatAltitude(ride.elevationGainMeters, t),
                    t.elevationGain,
                  )
                else
                  (maxSpeed, t.maximumSpeed),
              ],
            ),
            const Divider(height: KoloSpace.lg),
            Text(
              [
                '${t.totalTime}: $totalTime',
                if (climbed) '${t.maximumSpeed}: $maxSpeed',
              ].join(' · '),
              textAlign: TextAlign.center,
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}
