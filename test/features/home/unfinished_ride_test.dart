import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/app/app.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/db/schema.dart';
import 'package:pedali/features/rides/data/ride_repository.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:pedali/features/rides/providers/ride_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _UnfinishedRide implements RideRepository {
  final deleted = <int>[];

  @override
  Future<Ride?> findActiveRide() async => const Ride(
    id: 7,
    startedAt: 0,
    status: RideStatus.active,
    distanceMeters: 0,
    movingTimeMs: 0,
    elapsedTimeMs: 0,
    maxSpeedMps: 0,
    avgSpeedMps: 0,
    elevationGainMeters: 0,
  );

  @override
  Future<List<RideSegment>> getSegments(int rideId) async => [];

  @override
  Future<List<TrackPoint>> getTrackPoints(int rideId) async => [];

  @override
  Future<void> deleteRide(int rideId) async => deleted.add(rideId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('system back does not delete an unfinished ride', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final repo = _UnfinishedRide();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          finishedRidesProvider.overrideWithValue(const AsyncData([])),
          rideRepositoryProvider.overrideWithValue(repo),
        ],
        child: const PedaliApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Unfinished ride'), findsOneWidget);
    expect(repo.deleted, isEmpty);
  });
}
