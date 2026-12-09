import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/features/map/domain/elevation_gain.dart';

void main() {
  test('only climbs count, descents do not', () {
    expect(climbMeters([100, 110, 120, 90, 100]), 30);
  });

  test('noise around a flat stretch adds nothing', () {
    expect(climbMeters([100, 101, 100, 102, 100, 101]), 0);
  });

  test('a slow climb adds up once it passes the noise step', () {
    expect(climbMeters([100, 102, 104, 106]), 4);
  });

  var id = 0;
  TrackPoint point(double? altitude, int segment) => TrackPoint(
    id: id++,
    rideId: 1,
    segmentId: segment,
    ts: id * 1000,
    lat: 50.45,
    lon: 30.52,
    altitude: altitude,
    accuracy: 5,
  );

  test('a ride without altitude has no gain', () {
    expect(elevationGainMeters([point(null, 1), point(null, 1)]), isNull);
    expect(elevationGainMeters([]), isNull);
  });

  test('segments are not joined across a pause', () {
    final points = [
      for (var i = 0; i < 20; i++) point(100.0 + i, 1),
      for (var i = 0; i < 20; i++) point(300.0 + i, 2),
    ];

    final gain = elevationGainMeters(points)!;

    expect(gain, greaterThan(25));
    expect(gain, lessThan(45));
  });
}
