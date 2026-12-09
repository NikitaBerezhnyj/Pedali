import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedali/features/map/domain/altitude_smoother.dart';
import 'package:pedali/features/map/domain/route_point.dart';
import 'package:pedali/features/map/domain/route_simplifier.dart';
import 'package:pedali/features/map/domain/speed_smoother.dart';
import 'package:pedali/features/map/domain/track_segments.dart';
import 'package:pedali/features/rides/providers/track_points_provider.dart';

final routePointsProvider = FutureProvider.family<List<List<RoutePoint>>, int>((
  ref,
  rideId,
) async {
  final points = await ref.watch(trackPointsProvider(rideId).future);

  const simplifier = RouteSimplifier();

  return points.bySegment
      .map((segment) {
        final positions = segment.map((p) => LatLng(p.lat, p.lon)).toList();
        final speeds = smoothedSpeeds(segment);
        final altitudes = smoothedAltitudes(segment);
        final indexes = simplifier.simplifyIndexes(positions);

        return [
          for (final i in indexes)
            RoutePoint(
              position: positions[i],
              speedMps: speeds[i],
              altitudeMeters: altitudes[i],
            ),
        ];
      })
      .where((s) => s.length >= 2)
      .toList();
});
