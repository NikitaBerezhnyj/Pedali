import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/features/map/domain/altitude_smoother.dart';
import 'package:pedali/features/map/domain/track_segments.dart';

/// Total climbed height, or null when the ride has no altitude at all.
/// Segments are summed separately: a pause can move the rider between points
/// without any climbing.
double? elevationGainMeters(List<TrackPoint> points) {
  final segments = [
    for (final segment in points.bySegment)
      smoothedAltitudes(segment).nonNulls.toList(),
  ].where((altitudes) => altitudes.isNotEmpty).toList();
  if (segments.isEmpty) return null;

  return segments.map(climbMeters).reduce((a, b) => a + b);
}

/// A climb only counts once it exceeds [noiseMeters] above the lowest point
/// since the last counted climb, so what is left of the GPS noise after
/// smoothing does not add up to phantom hills.
double climbMeters(List<double> altitudes, {double noiseMeters = 3}) {
  var gain = 0.0;
  double? floor;

  for (final altitude in altitudes) {
    if (floor == null || altitude < floor) {
      floor = altitude;
    } else if (altitude - floor >= noiseMeters) {
      gain += altitude - floor;
      floor = altitude;
    }
  }

  return gain;
}
