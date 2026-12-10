import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/rides/domain/ride_month.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:pedali/features/rides/widgets/no_rides.dart';
import 'package:pedali/features/rides/widgets/ride_tile.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RideListScreen extends ConsumerWidget {
  const RideListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);

    return Scaffold(
      appBar: KoloAppBar(title: t.navRides),
      body: KoloAsyncView(
        value: ref.watch(finishedRidesProvider),
        loading: const KoloListSkeleton(),
        errorMessage: t.ridesLoadError,
        onRetry: () => ref.invalidate(finishedRidesProvider),
        data: (rides) {
          if (rides.isEmpty) return const NoRides();

          final months = groupByMonth(rides);

          return ListView.builder(
            padding: EdgeInsets.symmetric(
              horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
              vertical: KoloSpace.sm,
            ),
            itemCount: months.length,
            itemBuilder: (context, i) {
              final month = months[i];

              return Padding(
                padding: const EdgeInsets.only(bottom: KoloSpace.md),
                child: KoloSection(
                  title:
                      '${formatMonth(month.month, locale: t.localeName)} · '
                      '${units.formatDistance(month.distanceMeters, t)}',
                  children: [
                    for (final ride in month.rides) RideTile(ride: ride),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
