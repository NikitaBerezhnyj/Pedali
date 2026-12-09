import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/db/schema.dart';
import 'package:pedali/features/rides/domain/ride_records.dart';

void main() {
  Ride ride(int id, {double climb = 0}) => Ride(
    id: id,
    startedAt: 0,
    status: RideStatus.finished,
    distanceMeters: 5000,
    movingTimeMs: 0,
    elapsedTimeMs: 0,
    maxSpeedMps: 0,
    avgSpeedMps: 0,
    elevationGainMeters: climb,
  );

  test('the biggest climb record goes to the ride that climbed most', () {
    final records = RideRecords.fromRides([
      ride(1, climb: 120),
      ride(2, climb: 480),
      ride(3, climb: 90),
    ]);

    expect(records.biggestClimb?.id, 2);
  });

  test('rides without a climb hold no climb record', () {
    final records = RideRecords.fromRides([ride(1), ride(2)]);

    expect(records.biggestClimb, isNull);
  });
}
