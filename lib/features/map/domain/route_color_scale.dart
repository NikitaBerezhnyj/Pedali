import 'package:flutter/material.dart';
import 'package:pedali/features/map/domain/route_point.dart';

class RouteColorScale {
  const RouteColorScale._(this.min, this.max, this.palette);

  /// Spans the 5th to 95th percentile, so a few outliers do not flatten the
  /// colours of the rest of the route.
  factory RouteColorScale.fromValues(
    Iterable<double> values,
    List<Color> palette,
  ) {
    final sorted = values.toList()..sort();
    if (sorted.isEmpty) return RouteColorScale._(0, 0, palette);

    return RouteColorScale._(
      _percentile(sorted, 0.05),
      _percentile(sorted, 0.95),
      palette,
    );
  }

  factory RouteColorScale.speed(List<List<RoutePoint>> segments) =>
      RouteColorScale.fromValues(
        segments.expand((s) => s).map((p) => p.speedMps),
        speedPalette,
      );

  factory RouteColorScale.altitude(List<List<RoutePoint>> segments) =>
      RouteColorScale.fromValues(
        segments.expand((s) => s).map((p) => p.altitudeMeters).nonNulls,
        altitudePalette,
      );

  static const speedPalette = [
    Color(0xFF2563EB),
    Color(0xFF0891B2),
    Color(0xFF16A34A),
    Color(0xFFF59E0B),
    Color(0xFFEA580C),
  ];

  static const altitudePalette = [
    Color(0xFF312E81),
    Color(0xFF7E22CE),
    Color(0xFFDB2777),
    Color(0xFFF97316),
    Color(0xFFFACC15),
  ];

  final double min;
  final double max;
  final List<Color> palette;

  Color colorAt(double value) {
    if (max <= min) return palette[palette.length ~/ 2];

    final t = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final scaled = t * (palette.length - 1);
    final i = scaled.floor().clamp(0, palette.length - 2);

    return Color.lerp(palette[i], palette[i + 1], scaled - i)!;
  }

  static double _percentile(List<double> sorted, double p) =>
      sorted[((sorted.length - 1) * p).round()];
}
