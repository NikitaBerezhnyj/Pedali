import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/db/schema.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/achievements/domain/achievement.dart';
import 'package:pedali/features/achievements/domain/achievement_stats.dart';
import 'package:pedali/features/achievements/domain/newly_unlocked_achievements.dart';

void main() {
  Ride ride(
    int id, {
    double km = 1,
    double kmh = 10,
    int minutes = 10,
    double climb = 0,
  }) => Ride(
    id: id,
    startedAt: 0,
    status: RideStatus.finished,
    distanceMeters: km * 1000,
    movingTimeMs: minutes * Duration.millisecondsPerMinute,
    elapsedTimeMs: 0,
    maxSpeedMps: kmh / 3.6,
    avgSpeedMps: 0,
    elevationGainMeters: climb,
  );

  test('stats total the distance and keep the best of each ride', () {
    final stats = AchievementStats.fromRides([
      ride(1, km: 12, kmh: 36, minutes: 30),
      ride(2, km: 8, kmh: 18, minutes: 90),
    ]);

    expect(stats.rideCount, 2);
    expect(stats.totalKm, 20);
    expect(stats.bestRideKm, 12);
    expect(stats.maxSpeedKmh, closeTo(36, 0.001));
    expect(stats.longestRideHours, 1.5);
  });

  test('a target is achieved exactly when it is reached', () {
    final byId = {
      for (final a in evaluateAchievements(
        AchievementStats.fromRides([ride(1, km: 25)]),
        UnitSystem.metric,
      ))
        a.id: a,
    };

    expect(byId['rideDistance_25']!.achieved, isTrue);
    expect(byId['rideDistance_50']!.achieved, isFalse);
    expect(byId['rideDistance_50']!.progress, 0.5);
  });

  test('a first ride unlocks only the highest target of each metric', () {
    final unlocked = newlyUnlockedAchievements(
      [ride(1, km: 30, kmh: 15)],
      1,
      UnitSystem.metric,
    );

    expect(unlocked.map((a) => a.id), ['rideDistance_25', 'rideCount_1']);
  });

  test('achievements earned before the ride are not unlocked again', () {
    final unlocked = newlyUnlockedAchievements(
      [ride(1, km: 30, kmh: 15), ride(2, km: 26, kmh: 31)],
      2,
      UnitSystem.metric,
    );

    expect(unlocked.map((a) => a.id), ['maxSpeed_30']);
  });

  test('the best climb of a single ride is kept', () {
    final stats = AchievementStats.fromRides([
      ride(1, climb: 300),
      ride(2, climb: 750),
    ]);

    expect(stats.bestRideElevationM, 750);
  });

  test('a climb unlocks the highest ride elevation target it reaches', () {
    final unlocked = newlyUnlockedAchievements(
      [ride(1, km: 5, kmh: 10, climb: 0), ride(2, km: 5, kmh: 10, climb: 600)],
      2,
      UnitSystem.metric,
    );

    expect(unlocked.map((a) => a.id), ['rideElevation_500']);
  });

  test('miles have their own targets', () {
    final byId = {
      for (final a in evaluateAchievements(
        AchievementStats.fromRides([ride(1, km: 16.1)]),
        UnitSystem.imperial,
      ))
        a.id: a,
    };

    expect(byId['rideDistance_10']!.achieved, isTrue);
    expect(byId['rideElevation_300'], isNotNull);
    expect(byId['maxSpeed_15']!.achieved, isFalse);
  });
}
