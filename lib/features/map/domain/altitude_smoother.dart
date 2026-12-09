import 'package:pedali/core/db/app_database.dart';

/// Median of the neighbours: GPS altitude is noisy and spikes would otherwise
/// show up as hills. A point stays null when no neighbour has an altitude.
List<double?> smoothedAltitudes(List<TrackPoint> points, {int window = 9}) {
  final half = window ~/ 2;

  return List.generate(points.length, (i) {
    final from = (i - half).clamp(0, points.length - 1);
    final to = (i + half).clamp(0, points.length - 1);
    final known = [
      for (var j = from; j <= to; j++)
        if (points[j].altitude != null) points[j].altitude!,
    ]..sort();
    if (known.isEmpty) return null;

    return known[known.length ~/ 2];
  });
}
