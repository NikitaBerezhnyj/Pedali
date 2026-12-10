import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/core/widgets/stat_row.dart';
import 'package:pedali/features/rides/domain/ride_month.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class MonthCard extends ConsumerWidget {
  const MonthCard({super.key, required this.rides});

  final List<Ride> rides;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);

    final now = monthOf(DateTime.now());
    final month = groupByMonth(
      rides,
    ).firstWhere((m) => m.month == now, orElse: () => RideMonth(now, const []));

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KoloSpace.md,
          KoloSpace.lg,
          KoloSpace.md,
          KoloSpace.md,
        ),
        child: Column(
          children: [
            MergeSemantics(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      units.distanceValue(month.distanceMeters),
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: context.koloColors.accent,
                      ),
                    ),
                  ),
                  Text(
                    t.distanceThisMonth(units.distanceUnit(t)),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: KoloSpace.md),
            const Divider(),
            const SizedBox(height: KoloSpace.md),
            StatRow(
              large: true,
              stats: [
                ('${month.rides.length}', t.rideCountLabel(month.rides.length)),
                (formatDuration(month.movingTime, t), t.movingTime),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
