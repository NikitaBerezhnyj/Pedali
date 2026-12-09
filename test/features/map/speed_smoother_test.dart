import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/features/map/domain/speed_smoother.dart';

void main() {
  TrackPoint point(int second, double lat) => TrackPoint(
    id: second,
    rideId: 1,
    segmentId: 1,
    ts: second * 1000,
    lat: lat,
    lon: 30.52,
    accuracy: 5,
    speedMps: 0,
  );

  test('a reported speed of 0 is replaced with the speed between points', () {
    final speeds = smoothedSpeeds([point(0, 50.45), point(10, 50.451)]);

    expect(speeds, everyElement(closeTo(11.1, 0.2)));
  });
}
