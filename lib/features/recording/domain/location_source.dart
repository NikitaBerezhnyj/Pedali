import 'package:pedali/features/rides/domain/gps_track_point.dart';

enum LocationAccess { granted, serviceOff, denied }

abstract interface class LocationSource {
  Future<LocationAccess> ensurePermissions();
  Future<void> openSettings(LocationAccess access);
  Stream<GPSTrackPoint> positions({required String notificationText});
}
