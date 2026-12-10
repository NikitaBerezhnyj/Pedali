import 'package:flutter/material.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/rides/domain/ride_records.dart';
import 'package:pedali/l10n/app_localizations.dart';

extension RideRecordUi on RideRecord {
  IconData get icon => switch (this) {
    RideRecord.distance => Icons.straighten_rounded,
    RideRecord.time => Icons.timer_rounded,
    RideRecord.avgSpeed => Icons.speed_rounded,
    RideRecord.maxSpeed => Icons.bolt_rounded,
    RideRecord.climb => Icons.terrain_rounded,
  };

  String label(AppLocalizations t) => switch (this) {
    RideRecord.distance => t.recordLongestDistance,
    RideRecord.time => t.recordLongestTime,
    RideRecord.avgSpeed => t.recordHighestAvgSpeed,
    RideRecord.maxSpeed => t.recordHighestMaxSpeed,
    RideRecord.climb => t.recordBiggestClimb,
  };

  String value(Ride ride, UnitSystem units, AppLocalizations t) =>
      switch (this) {
        RideRecord.distance => units.formatDistance(ride.distanceMeters, t),
        RideRecord.time => formatDuration(
          Duration(milliseconds: ride.movingTimeMs),
          t,
        ),
        RideRecord.avgSpeed => units.formatSpeed(ride.avgSpeedMps, t),
        RideRecord.maxSpeed => units.formatSpeed(ride.maxSpeedMps, t),
        RideRecord.climb => units.formatAltitude(ride.elevationGainMeters, t),
      };
}
