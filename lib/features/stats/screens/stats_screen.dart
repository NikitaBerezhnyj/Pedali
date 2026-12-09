import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/rides/providers/records_provider.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/features/stats/providers/monthly_stats_provider.dart';
import 'package:pedali/features/stats/widgets/record_tile.dart';
import 'package:pedali/l10n/app_localizations.dart';

String _monthLabel(String key, String locale) {
  final parts = key.split('-');
  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);

  return DateFormat.yMMMM(locale).format(DateTime(year, month));
}

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();

    final units = ref.watch(unitsProvider);
    final records = ref.watch(recordsProvider);
    final monthly = ref.watch(monthlyStatsProvider);

    return Scaffold(
      appBar: KoloAppBar(title: t.statsTitle),
      body: records.isEmpty
          ? KoloEmptyState(
              icon: Icons.emoji_events_rounded,
              title: t.statsEmptyTitle,
              message: t.statsEmptyDescription,
            )
          : ListView(
              padding: EdgeInsets.symmetric(
                horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
                vertical: KoloSpace.md,
              ),
              children: [
                KoloSection(
                  title: t.recordsTitle,
                  children: [
                    RecordTile(
                      icon: Icons.straighten_rounded,
                      label: t.recordLongestDistance,
                      ride: records.longestDistance,
                      locale: locale,
                      valueBuilder: (ride) =>
                          units.formatDistance(ride.distanceMeters, t),
                    ),
                    RecordTile(
                      icon: Icons.timer_rounded,
                      label: t.recordLongestTime,
                      ride: records.longestTime,
                      locale: locale,
                      valueBuilder: (ride) => formatDuration(
                        Duration(milliseconds: ride.movingTimeMs),
                        t,
                      ),
                    ),
                    RecordTile(
                      icon: Icons.speed_rounded,
                      label: t.recordHighestAvgSpeed,
                      ride: records.highestAvgSpeed,
                      locale: locale,
                      valueBuilder: (ride) =>
                          units.formatSpeed(ride.avgSpeedMps, t),
                    ),
                    RecordTile(
                      icon: Icons.bolt_rounded,
                      label: t.recordHighestMaxSpeed,
                      ride: records.highestMaxSpeed,
                      locale: locale,
                      valueBuilder: (ride) =>
                          units.formatSpeed(ride.maxSpeedMps, t),
                    ),
                    RecordTile(
                      icon: Icons.terrain_rounded,
                      label: t.recordBiggestClimb,
                      ride: records.biggestClimb,
                      locale: locale,
                      valueBuilder: (ride) =>
                          units.formatAltitude(ride.elevationGainMeters, t),
                    ),
                  ],
                ),
                const SizedBox(height: KoloSpace.md),
                KoloAsyncView(
                  value: monthly,
                  loading: const KoloSkeleton(
                    width: double.infinity,
                    height: 72,
                    borderRadius: KoloRadius.container,
                  ),
                  errorMessage: t.monthlyStatsErrorTitle,
                  onRetry: () => ref.invalidate(monthlyStatsProvider),
                  data: (months) => KoloSection(
                    title: t.monthlyStatsTitle,
                    children: [
                      if (months.isEmpty)
                        ListTile(title: Text(t.monthlyStatsEmpty)),
                      for (final month in months)
                        ListTile(
                          title: Text(
                            units.formatDistance(month.totalDistanceMeters, t),
                            style: theme.textTheme.titleLarge,
                          ),
                          subtitle: Text(
                            '${_monthLabel(month.monthKey, locale)}\n'
                            '${t.monthlyStatsSubtitle(month.rideCount, formatDuration(Duration(milliseconds: month.totalMovingTimeMs), t))}',
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
