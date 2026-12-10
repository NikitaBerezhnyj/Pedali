import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/app/route_colors.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/features/map/providers/simplified_route_provider.dart';
import 'package:pedali/features/rides/screens/ride_detail_screen.dart';
import 'package:pedali/features/rides/widgets/ride_tile.dart';
import 'package:pedali/features/share/widgets/route_painter.dart';
import 'package:pedali/l10n/app_localizations.dart';

/// The shape of the latest route, drawn without map tiles so home opens
/// instantly and offline.
class LastRideCard extends ConsumerWidget {
  const LastRideCard({super.key, required this.ride});

  final Ride ride;

  static const _shapeHeight = 140.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final route = ref.watch(simplifiedRouteProvider(ride.id)).value;
    final ends = Theme.of(context).extension<RouteColors>()!;
    final seed = context.koloColors.seed;

    return KoloSection(
      title: t.lastRideTitle,
      children: [
        // The whole card opens the ride, the drawing of the route included.
        InkWell(
          onTap: () => Navigator.push(context, RideDetailScreen.route(ride.id)),
          child: Column(
            children: [
              if (route != null && route.isNotEmpty)
                ExcludeSemantics(
                  child: CustomPaint(
                    size: const Size(double.infinity, _shapeHeight),
                    painter: RoutePainter(
                      segments: route,
                      color: seed,
                      startColor: Theme.of(context).colorScheme.outline,
                      endColor: ends.end,
                    ),
                  ),
                ),
              RideTile(ride: ride, tappable: false),
            ],
          ),
        ),
      ],
    );
  }
}
