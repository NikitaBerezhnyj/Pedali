import 'package:pedali/core/db/app_database.dart';

class RideMonth {
  const RideMonth(this.month, this.rides);

  /// The first day of the month, local time.
  final DateTime month;
  final List<Ride> rides;

  double get distanceMeters =>
      rides.fold(0, (sum, r) => sum + r.distanceMeters);

  Duration get movingTime =>
      Duration(milliseconds: rides.fold(0, (sum, r) => sum + r.movingTimeMs));
}

DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

/// Newest month first; the rides of a month keep their order.
List<RideMonth> groupByMonth(List<Ride> rides) {
  final months = <DateTime, List<Ride>>{};
  for (final ride in rides) {
    final started = DateTime.fromMillisecondsSinceEpoch(ride.startedAt);
    (months[monthOf(started)] ??= []).add(ride);
  }

  return [for (final e in months.entries) RideMonth(e.key, e.value)]
    ..sort((a, b) => b.month.compareTo(a.month));
}
