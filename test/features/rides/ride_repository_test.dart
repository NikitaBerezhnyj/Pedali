import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/db/schema.dart';
import 'package:pedali/features/rides/data/ride_repository.dart';
import 'package:pedali/features/rides/domain/gps_track_point.dart';
import 'package:pedali/features/rides/domain/ride_stats.dart';
import 'package:pedali/features/rides/domain/ride_month.dart';

void main() {
  late AppDatabase db;
  late RideRepository rides;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    rides = RideRepository(db);
  });
  tearDown(() => db.close());

  DateTime at(int seconds) => DateTime.utc(2026, 9, 15, 12, 0, seconds);

  GPSTrackPoint sample(int seconds, {double? speed, double? altitude}) =>
      GPSTrackPoint(
        time: at(seconds),
        lat: 50.45,
        lon: 30.52,
        accuracyMeters: 5,
        altitudeMeters: altitude,
        speedMps: speed,
      );

  const stats = RideStats(
    distanceMeters: 1500,
    movingTime: Duration(minutes: 5),
    maxSpeedMps: 8,
  );

  Future<int> finishedRide(DateTime start) async {
    final id = await rides.startRide(start);
    await rides.finishRide(id, start.add(const Duration(minutes: 6)), stats);
    return id;
  }

  test('a ride is active until finished, then kept with its stats', () async {
    final id = await rides.startRide(at(0));
    expect((await rides.findActiveRide())?.id, id);
    expect(await rides.getFinishedRides(), isEmpty);

    await rides.finishRide(id, at(30), stats, elevationGainMeters: 42);

    expect(await rides.findActiveRide(), isNull);
    final ride = (await rides.getFinishedRides()).single;
    expect(ride.status, RideStatus.finished);
    expect(ride.distanceMeters, 1500);
    expect(ride.movingTimeMs, 300000);
    expect(ride.maxSpeedMps, 8);
    expect(ride.avgSpeedMps, 5);
    expect(ride.elevationGainMeters, 42);
  });

  test('finished rides are listed newest first', () async {
    final older = await finishedRide(at(0));
    final newer = await finishedRide(at(10));
    await rides.startRide(at(20));

    final listed = await rides.watchFinishedRides().first;

    expect(listed.map((r) => r.id), [newer, older]);
  });

  test('track points come back in time order', () async {
    final id = await rides.startRide(at(0));
    final segment = await rides.openSegment(id, at(0));

    await rides.insertPoints(id, segment, [
      sample(9, speed: 4, altitude: 187.5),
      sample(3),
    ]);

    final points = await rides.getTrackPoints(id);
    expect(points.map((p) => p.ts), [
      at(3).millisecondsSinceEpoch,
      at(9).millisecondsSinceEpoch,
    ]);
    expect(points.map((p) => p.speedMps), [null, 4]);
    expect(points.map((p) => p.altitude), [null, 187.5]);
  });

  test('deleting a ride leaves the other rides whole', () async {
    Future<int> recorded() async {
      final id = await finishedRide(at(0));
      final segment = await rides.openSegment(id, at(0));
      await rides.insertPoints(id, segment, [sample(1)]);
      return id;
    }

    final deleted = await recorded();
    final kept = await recorded();

    await rides.deleteRide(deleted);

    expect(await rides.getRide(deleted), isNull);
    expect(await rides.getSegments(deleted), isEmpty);
    expect(await rides.getTrackPoints(deleted), isEmpty);
    expect(await rides.getSegments(kept), hasLength(1));
    expect(await rides.getTrackPoints(kept), hasLength(1));
  });

  test('recovery closes open segments at their last point', () async {
    final id = await rides.startRide(at(0));
    final closed = await rides.openSegment(id, at(0));
    await rides.closeSegment(closed, at(2));
    final withPoints = await rides.openSegment(id, at(10));
    await rides.insertPoints(id, withPoints, [sample(11), sample(14)]);
    await rides.openSegment(id, at(20));

    await rides.closeOrphanedSegments(id);

    expect((await rides.getSegments(id)).map((s) => s.endedAt), [
      at(2).millisecondsSinceEpoch,
      at(14).millisecondsSinceEpoch,
      at(20).millisecondsSinceEpoch,
    ]);
  });

  test('monthly stats add up finished rides, newest month first', () async {
    await finishedRide(DateTime(2026, 8, 15, 12));
    await finishedRide(DateTime(2026, 9, 14, 12));
    await finishedRide(DateTime(2026, 9, 15, 12));
    await rides.startRide(DateTime(2026, 9, 16, 12));

    final months = groupByMonth(await rides.getFinishedRides());

    expect(months.map((m) => m.month), [DateTime(2026, 9), DateTime(2026, 8)]);
    expect(months.first.rides, hasLength(2));
    expect(months.first.distanceMeters, 3000);
    expect(months.first.movingTime, const Duration(minutes: 10));
  });
}
