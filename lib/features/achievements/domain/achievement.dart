import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/achievements/domain/achievement_stats.dart';

enum AchievementMetric {
  rideDistance,
  totalDistance,
  rideCount,
  maxSpeed,
  rideDuration,
  rideElevation;

  double valueOf(AchievementStats stats, UnitSystem units) {
    final imperial = units == UnitSystem.imperial;
    final perKm = imperial ? 1000 / metersPerMile : 1.0;

    return switch (this) {
      AchievementMetric.rideDistance => stats.bestRideKm * perKm,
      AchievementMetric.totalDistance => stats.totalKm * perKm,
      AchievementMetric.rideCount => stats.rideCount.toDouble(),
      AchievementMetric.maxSpeed => stats.maxSpeedKmh * perKm,
      AchievementMetric.rideDuration => stats.longestRideHours,
      AchievementMetric.rideElevation =>
        stats.bestRideElevationM * (imperial ? feetPerMeter : 1),
    };
  }
}

class Achievement {
  const Achievement({
    required this.metric,
    required this.target,
    required this.value,
    required this.units,
  });

  final AchievementMetric metric;

  final int target;

  final double value;

  final UnitSystem units;

  String get id => '${metric.name}_$target';

  bool get achieved => value >= target;

  double get progress => (value / target).clamp(0.0, 1.0).toDouble();
}

const _metricTargets = <AchievementMetric, List<int>>{
  AchievementMetric.rideDistance: [10, 25, 50, 100],
  AchievementMetric.totalDistance: [100, 500, 1000],
  AchievementMetric.rideCount: [1, 10, 50],
  AchievementMetric.maxSpeed: [20, 30, 40],
  AchievementMetric.rideDuration: [1, 2, 3],
  AchievementMetric.rideElevation: [100, 300, 500, 1000],
};

const _imperialTargets = <AchievementMetric, List<int>>{
  AchievementMetric.rideDistance: [10, 25, 50, 100],
  AchievementMetric.totalDistance: [100, 500, 1000],
  AchievementMetric.rideCount: [1, 10, 50],
  AchievementMetric.maxSpeed: [15, 20, 25],
  AchievementMetric.rideDuration: [1, 2, 3],
  AchievementMetric.rideElevation: [300, 1000, 1500, 3000],
};

List<Achievement> evaluateAchievements(
  AchievementStats stats,
  UnitSystem units,
) {
  final targets = units == UnitSystem.imperial
      ? _imperialTargets
      : _metricTargets;

  return [
    for (final entry in targets.entries)
      for (final target in entry.value)
        Achievement(
          metric: entry.key,
          target: target,
          value: entry.key.valueOf(stats, units),
          units: units,
        ),
  ];
}
