import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/core/widgets/stat_row.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RideSummaryCard extends ConsumerWidget {
  const RideSummaryCard({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KoloSpace.md,
          vertical: KoloSpace.lg,
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                units.formatDistance(ride.distanceMeters, t),
                style: theme.textTheme.displayMedium?.copyWith(
                  color: cs.primary,
                ),
              ),
            ),
            Text(
              '${formatRideDay(ride.startedAt, locale: t.localeName)} · '
              '${formatTime(ride.startedAt, locale: t.localeName)}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: KoloSpace.md),
            const Divider(),
            const SizedBox(height: KoloSpace.md),
            StatRow(
              large: true,
              stats: [
                (
                  formatDuration(Duration(milliseconds: ride.movingTimeMs), t),
                  t.movingTime,
                ),
                (
                  formatDuration(Duration(milliseconds: ride.elapsedTimeMs), t),
                  t.totalTime,
                ),
              ],
            ),
            const SizedBox(height: KoloSpace.md),
            StatRow(
              stats: [
                (units.formatSpeed(ride.avgSpeedMps, t), t.averageSpeed),
                (units.formatSpeed(ride.maxSpeedMps, t), t.maximumSpeed),
                if (ride.elevationGainMeters > 0)
                  (
                    units.formatAltitude(ride.elevationGainMeters, t),
                    t.elevationGain,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
