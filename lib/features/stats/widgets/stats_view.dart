import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/rides/domain/ride_month.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:pedali/features/rides/providers/records_provider.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/features/stats/widgets/record_tile.dart';
import 'package:pedali/l10n/app_localizations.dart';

class StatsView extends ConsumerWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);
    final records = ref.watch(recordsProvider);

    return KoloAsyncView(
      value: ref.watch(finishedRidesProvider),
      loading: const KoloListSkeleton(),
      errorMessage: t.ridesLoadError,
      onRetry: () => ref.invalidate(finishedRidesProvider),
      data: (rides) {
        if (records.isEmpty) {
          return KoloEmptyState(
            icon: Icons.emoji_events_rounded,
            title: t.statsEmptyTitle,
            message: t.statsEmptyDescription,
          );
        }

        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
            vertical: KoloSpace.sm,
          ),
          children: [
            KoloSection(
              title: t.recordsTitle,
              children: [
                for (final record in records.held)
                  RecordTile(record: record.$1, ride: record.$2),
              ],
            ),
            const SizedBox(height: KoloSpace.md),
            KoloSection(
              title: t.monthlyStatsTitle,
              children: [
                for (final month in groupByMonth(rides))
                  ListTile(
                    title: Text(formatMonth(month.month, locale: t.localeName)),
                    subtitle: Text(
                      t.monthlyStatsSubtitle(
                        month.rides.length,
                        formatDuration(month.movingTime, t),
                      ),
                    ),
                    trailing: Text(
                      units.formatDistance(month.distanceMeters, t),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontFeatures: koloTabularFigures,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
