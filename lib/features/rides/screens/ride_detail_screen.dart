import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/map/providers/route_points_provider.dart';
import 'package:pedali/features/map/providers/simplified_route_provider.dart';
import 'package:pedali/features/map/screens/route_fullscreen_screen.dart';
import 'package:pedali/features/map/widgets/route_map.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:pedali/features/rides/providers/records_provider.dart';
import 'package:pedali/features/rides/providers/ride_provider.dart';
import 'package:pedali/features/rides/providers/ride_repository_provider.dart';
import 'package:pedali/features/rides/widgets/record_ui.dart';
import 'package:pedali/features/rides/widgets/ride_summary_card.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/features/share/domain/share_card_data.dart';
import 'package:pedali/features/share/screens/ride_share_screen.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RideDetailScreen extends ConsumerWidget {
  const RideDetailScreen({super.key, required this.rideId});

  final int rideId;

  static Route<void> route(int rideId) =>
      MaterialPageRoute<void>(builder: (_) => RideDetailScreen(rideId: rideId));

  bool _hasRoute(List<List<LatLng>> route) =>
      route.expand((s) => s).length >= 2;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;

    final ok = await showKoloConfirm(
      context,
      title: t.deleteRideTitle,
      message: t.deleteRideMessage,
      confirmLabel: KoloLocalizations.of(context).delete,
      destructive: true,
    );

    if (!ok || !context.mounted) return;

    await ref.read(rideRepositoryProvider).deleteRide(rideId);
    ref.invalidate(finishedRidesProvider);

    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  void _share(
    BuildContext context,
    Ride ride,
    List<List<LatLng>> route,
    UnitSystem units,
    AppLocalizations t,
  ) {
    Navigator.push(
      context,
      RideShareScreen.route(
        RideShareCardData(
          segments: route,
          distance: units.formatDistance(ride.distanceMeters, t),
          movingTime: formatDuration(
            Duration(milliseconds: ride.movingTimeMs),
            t,
          ),
          avgSpeed: units.formatSpeed(ride.avgSpeedMps, t),
          maxSpeed: units.formatSpeed(ride.maxSpeedMps, t),
          date: formatStartedAt(ride.startedAt, locale: t.localeName),
          elevationGain: ride.elevationGainMeters > 0
              ? units.formatAltitude(ride.elevationGainMeters, t)
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    final rideAsync = ref.watch(rideProvider(rideId));
    final routeAsync = ref.watch(simplifiedRouteProvider(rideId));
    final records = ref.watch(recordsProvider);
    final units = ref.watch(unitsProvider);

    final currentRide = rideAsync.value;
    final currentRoute = routeAsync.value;

    return Scaffold(
      appBar: KoloAppBar(
        title: t.rideDetailsTitle,
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: KoloLocalizations.of(context).share,
            onPressed:
                currentRide != null &&
                    currentRoute != null &&
                    _hasRoute(currentRoute)
                ? () => _share(context, currentRide, currentRoute, units, t)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: KoloLocalizations.of(context).delete,
            onPressed: currentRide == null
                ? null
                : () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: KoloAsyncView(
        value: rideAsync,
        loading: const KoloListSkeleton(),
        errorMessage: t.rideLoadError,
        onRetry: () => ref.invalidate(rideProvider(rideId)),
        data: (ride) {
          if (ride == null) {
            return KoloEmptyState(
              icon: Icons.directions_bike_rounded,
              title: t.rideNotFoundTitle,
              message: t.rideNotFoundDescription,
            );
          }

          final held = [
            for (final (record, holder) in records.held)
              if (holder.id == ride.id) record,
          ];

          return SafeArea(
            top: false,
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
                vertical: KoloSpace.md,
              ),
              children: [
                RideSummaryCard(ride: ride),
                const SizedBox(height: KoloSpace.md),
                KoloAsyncView(
                  value: ref.watch(routePointsProvider(rideId)),
                  loading: const KoloSkeleton(
                    width: double.infinity,
                    height: RouteMap.defaultHeight,
                    borderRadius: KoloRadius.container,
                  ),
                  stateHeight: RouteMap.defaultHeight,
                  errorMessage: t.routeLoadError,
                  onRetry: () => ref.invalidate(routePointsProvider(rideId)),
                  data: (route) => RouteMap(
                    segments: route,
                    onExpand: () => Navigator.push(
                      context,
                      RouteFullscreenScreen.route(route),
                    ),
                  ),
                ),
                if (held.isNotEmpty) ...[
                  const SizedBox(height: KoloSpace.md),
                  KoloSection(
                    title: t.recordsTitle,
                    children: [
                      for (final record in held)
                        ListTile(
                          leading: KoloMark(
                            record.icon,
                            size: 40,
                            filled: true,
                          ),
                          title: Text(record.label(t)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
