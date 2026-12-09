import 'package:pedali/core/db/app_database.dart';

extension TrackSegments on List<TrackPoint> {
  List<List<TrackPoint>> get bySegment {
    final segments = <int, List<TrackPoint>>{};
    for (final point in this) {
      (segments[point.segmentId] ??= []).add(point);
    }

    return segments.values.toList();
  }
}
