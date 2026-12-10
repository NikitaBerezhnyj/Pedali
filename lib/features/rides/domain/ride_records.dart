import 'package:pedali/core/db/app_database.dart';

enum RideRecord { distance, time, avgSpeed, maxSpeed, climb }

class RideRecords {
  const RideRecords({
    this.longestDistance,
    this.longestTime,
    this.highestAvgSpeed,
    this.highestMaxSpeed,
    this.biggestClimb,
  });

  static const minDistanceForSpeedRecord = 1000.0;

  final Ride? longestDistance;
  final Ride? longestTime;
  final Ride? highestAvgSpeed;
  final Ride? highestMaxSpeed;
  final Ride? biggestClimb;

  /// The records some ride holds.
  List<(RideRecord, Ride)> get held => [
    if (longestDistance case final r?) (RideRecord.distance, r),
    if (longestTime case final r?) (RideRecord.time, r),
    if (highestAvgSpeed case final r?) (RideRecord.avgSpeed, r),
    if (highestMaxSpeed case final r?) (RideRecord.maxSpeed, r),
    if (biggestClimb case final r?) (RideRecord.climb, r),
  ];

  bool get isEmpty => held.isEmpty;

  factory RideRecords.fromRides(List<Ride> rides) {
    final speedCandidates = rides.where(
      (ride) => ride.distanceMeters >= minDistanceForSpeedRecord,
    );

    return RideRecords(
      longestDistance: _best(rides, (r) => r.distanceMeters),
      longestTime: _best(rides, (r) => r.movingTimeMs),
      highestAvgSpeed: _best(speedCandidates, (r) => r.avgSpeedMps),
      highestMaxSpeed: _best(speedCandidates, (r) => r.maxSpeedMps),
      biggestClimb: _best(
        rides.where((ride) => ride.elevationGainMeters > 0),
        (r) => r.elevationGainMeters,
      ),
    );
  }

  static Ride? _best(Iterable<Ride> rides, num Function(Ride ride) value) {
    if (rides.isEmpty) return null;

    return rides.reduce((a, b) => value(a) > value(b) ? a : b);
  }
}
