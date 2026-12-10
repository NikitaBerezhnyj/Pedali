import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/features/recording/domain/location_source.dart';
import 'package:pedali/features/recording/providers/location_source_provider.dart';
import 'package:pedali/features/recording/providers/recorder_controller_provider.dart';
import 'package:pedali/features/rides/data/ride_repository.dart';
import 'package:pedali/features/rides/domain/gps_track_point.dart';
import 'package:pedali/features/rides/providers/ride_repository_provider.dart';

class _Location implements LocationSource {
  final points = StreamController<GPSTrackPoint>(
    sync: true,
    // The default cancel future lives outside the test's fake clock.
    onCancel: () async {},
  );

  void emit(int second, double lat, double speedMps) => points.add(
    GPSTrackPoint(
      time: DateTime.utc(2026).add(Duration(seconds: second)),
      lat: lat,
      lon: 30,
      accuracyMeters: 5,
      speedMps: speedMps,
    ),
  );

  @override
  Future<LocationAccess> ensurePermissions() async => LocationAccess.granted;

  @override
  Future<void> openSettings(LocationAccess access) async {}

  @override
  Stream<GPSTrackPoint> positions({required String notificationText}) =>
      points.stream;
}

class _Repo implements RideRepository {
  @override
  Future<int> startRide(DateTime startedAt) async => 1;

  @override
  Future<int> openSegment(int rideId, DateTime startedAt) async => 1;

  @override
  Future<void> closeSegment(int segmentId, DateTime endedAt) async {}

  @override
  Future<void> insertPoints(
    int rideId,
    int segmentId,
    List<GPSTrackPoint> samples,
  ) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('speed and signal follow what the GPS still reports', (
    tester,
  ) async {
    final location = _Location();
    final container = ProviderContainer(
      overrides: [
        locationSourceProvider.overrideWithValue(location),
        rideRepositoryProvider.overrideWithValue(_Repo()),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(recorderControllerProvider.notifier);
    state() => container.read(recorderControllerProvider);

    await controller.start(notificationText: '');

    location.emit(0, 50, 5);
    location.emit(1, 50.000001, 0);
    expect(state().currentSpeedMps, 0);
    expect(state().trackPoints, hasLength(1));

    location.emit(2, 50.0001, 5);
    await tester.pump(const Duration(seconds: 6));
    expect(state().currentSpeedMps, isNull);
    expect(state().gpsAccuracy, isNull);

    location.points.addError('off');
    await tester.pump(const Duration(seconds: 2));
    expect(state().locationError, isTrue);

    location.emit(10, 50.0002, 5);
    expect(state().locationError, isFalse);

    final paused = controller.pause();
    await tester.pump();
    await paused;
    expect(state().currentSpeedMps, isNull);
  });
}
