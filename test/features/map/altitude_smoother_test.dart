import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/features/map/domain/altitude_smoother.dart';

void main() {
  TrackPoint point(int second, double? altitude) => TrackPoint(
    id: second,
    rideId: 1,
    segmentId: 1,
    ts: second * 1000,
    lat: 50.45,
    lon: 30.52,
    altitude: altitude,
    accuracy: 5,
  );

  test('a single spike does not survive smoothing', () {
    final altitudes = smoothedAltitudes([
      point(0, 100),
      point(1, 101),
      point(2, 160),
      point(3, 102),
      point(4, 103),
    ], window: 5);

    expect(altitudes[2], 102);
  });

  test('missing altitudes are skipped, and all missing stays null', () {
    final mixed = smoothedAltitudes([point(0, null), point(1, 120)]);
    final none = smoothedAltitudes([point(0, null), point(1, null)]);

    expect(mixed, [120, 120]);
    expect(none, [null, null]);
  });
}
