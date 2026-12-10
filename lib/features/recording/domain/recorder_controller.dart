import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/features/map/domain/elevation_gain.dart';
import 'package:pedali/features/recording/domain/recorder_state.dart';
import 'package:pedali/features/recording/domain/ride_recovery_info.dart';
import 'package:pedali/features/rides/data/ride_repository.dart';
import 'package:pedali/features/recording/domain/location_source.dart';
import 'package:pedali/features/recording/providers/location_source_provider.dart';
import 'package:pedali/features/recording/domain/location_filter.dart';
import 'package:pedali/features/recording/domain/ride_accumulator.dart';
import 'package:pedali/features/rides/domain/gps_track_point.dart';
import 'package:pedali/features/rides/providers/ride_repository_provider.dart';

const _minSavableDistanceMeters = 100.0;
const _flushInterval = Duration(seconds: 5);
const _tickInterval = Duration(seconds: 1);
const _signalTimeout = Duration(seconds: 5);

const _autoPauseAfter = Duration(seconds: 20);

const _autoResumeAfter = Duration(seconds: 4);

class RecorderController extends Notifier<RecorderState> {
  StreamSubscription<GPSTrackPoint>? _positionSub;
  Timer? _flushTimer;
  Timer? _tickTimer;
  Timer? _signalTimer;

  final _accumulator = RideAccumulator();
  final _filter = const LocationFilter();
  final _pendingPoints = <GPSTrackPoint>[];

  int? _segmentId;
  DateTime? _segmentStartedAt;
  Duration _elapsedBeforeCurrentSegment = Duration.zero;

  DateTime? _badSince;
  DateTime? _goodSince;

  bool _starting = false;
  String _notificationText = 'Pedali';

  RideRepository get _repo => ref.read(rideRepositoryProvider);
  LocationSource get _location => ref.read(locationSourceProvider);

  @override
  RecorderState build() {
    ref.onDispose(_cancelAll);
    return const RecorderState();
  }

  Future<Ride?> checkForActiveRide() => _repo.findActiveRide();

  Future<RideRecoveryInfo> getStaleRideInfo(Ride ride) async {
    final segments = await _repo.getSegments(ride.id);
    final points = await _repo.getTrackPoints(ride.id);

    final acc = RideAccumulator();
    for (final seg in segments) {
      acc.startNewSegment();
      for (final tp in points.where((p) => p.segmentId == seg.id)) {
        acc.addPoint(_sampleFromTrackPoint(tp));
      }
    }

    return RideRecoveryInfo(
      distanceMeters: acc.stats.distanceMeters,
      movingTime: acc.stats.movingTime,
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        ride.startedAt,
        isUtc: true,
      ),
    );
  }

  Future<void> resumeStaleRide(
    Ride ride, {
    required String notificationText,
  }) async {
    final segments = await _repo.getSegments(ride.id);
    final points = await _repo.getTrackPoints(ride.id);

    _notificationText = notificationText;

    _accumulator.reset();
    final track = <LatLng>[];
    var elapsedSoFar = Duration.zero;

    for (final seg in segments) {
      _accumulator.startNewSegment();
      final segPoints = points.where((p) => p.segmentId == seg.id).toList();

      for (final tp in segPoints) {
        _accumulator.addPoint(_sampleFromTrackPoint(tp));
        track.add(LatLng(tp.lat, tp.lon));
      }

      final endedAtMs =
          seg.endedAt ??
          (segPoints.isNotEmpty ? segPoints.last.ts : seg.startedAt);
      elapsedSoFar += Duration(milliseconds: endedAtMs - seg.startedAt);
    }

    await _repo.closeOrphanedSegments(ride.id);

    final stats = _accumulator.stats;
    _elapsedBeforeCurrentSegment = elapsedSoFar;
    _segmentId = null;
    _segmentStartedAt = null;
    _badSince = null;
    _goodSince = null;
    _pendingPoints.clear();

    state = RecorderState(
      status: RecorderStatus.paused,
      rideId: ride.id,
      distanceMeters: stats.distanceMeters,
      movingTime: stats.movingTime,
      elapsedTime: elapsedSoFar,
      avgSpeedMps: stats.avgSpeedMps,
      maxSpeedMps: stats.maxSpeedMps,
      trackPoints: track,
      currentPosition: track.isNotEmpty ? track.last : null,
    );
  }

  GPSTrackPoint _sampleFromTrackPoint(TrackPoint tp) => GPSTrackPoint(
    time: DateTime.fromMillisecondsSinceEpoch(tp.ts, isUtc: true),
    lat: tp.lat,
    lon: tp.lon,
    accuracyMeters: tp.accuracy,
    speedMps: tp.speedMps,
  );

  Future<void> discardStaleRide(Ride ride) => _repo.deleteRide(ride.id);

  Future<LocationAccess> start({required String notificationText}) async {
    if (state.status != RecorderStatus.idle || _starting) {
      return LocationAccess.granted;
    }

    _starting = true;

    try {
      final access = await _location.ensurePermissions();
      if (access != LocationAccess.granted) return access;

      _notificationText = notificationText;

      _accumulator.reset();
      final now = DateTime.now().toUtc();
      final rideId = await _repo.startRide(now);

      _elapsedBeforeCurrentSegment = Duration.zero;
      _badSince = null;
      _goodSince = null;

      state = RecorderState(status: RecorderStatus.recording, rideId: rideId);

      await _openSegmentAndListen(rideId);
      _tickTimer = Timer.periodic(_tickInterval, (_) => _tick());

      return access;
    } finally {
      _starting = false;
    }
  }

  Future<void> pause() async {
    if (state.status != RecorderStatus.recording) return;
    await _closeCurrentSegment();
    _tickTimer?.cancel();
    state = state.copyWith(
      status: RecorderStatus.paused,
      locationError: false,
      clearSpeed: true,
    );
  }

  Future<void> resume() async {
    if (state.status != RecorderStatus.paused) return;
    state = state.copyWith(status: RecorderStatus.recording);
    await _openSegmentAndListen(state.rideId!);
    _tickTimer = Timer.periodic(_tickInterval, (_) => _tick());
  }

  Future<void> stop() async {
    if (!state.isActive) return;

    state = state.copyWith(status: RecorderStatus.saving);
    await _closeCurrentSegment();
    _tickTimer?.cancel();

    final rideId = state.rideId!;
    final now = DateTime.now().toUtc();
    final stats = _accumulator.stats;

    final elevationGain = elevationGainMeters(
      await _repo.getTrackPoints(rideId),
    );
    await _repo.finishRide(
      rideId,
      now,
      stats,
      elevationGainMeters: elevationGain ?? 0,
    );
    await _repo.setElapsedTime(rideId, state.elapsedTime);

    state = state.copyWith(status: RecorderStatus.idle);
  }

  bool get isSavable => state.distanceMeters >= _minSavableDistanceMeters;

  Future<void> discardLastRide() async {
    final id = state.rideId;
    if (id != null) await _repo.deleteRide(id);
    _resetLocalState();
  }

  void acknowledgeSaved() => _resetLocalState();

  Future<void> _openSegmentAndListen(int rideId) async {
    await _openNewSegmentOnly(rideId);
    _pendingPoints.clear();

    _positionSub = _location
        .positions(notificationText: _notificationText)
        .listen(
          _onPoint,
          onError: (Object e) {
            debugPrint('Location stream: $e');
            state = state.copyWith(
              locationError: true,
              clearSpeed: true,
              clearAccuracy: true,
            );
          },
        );
    _watchSignal();
    _flushTimer = Timer.periodic(_flushInterval, (_) => _flush());
  }

  Future<void> _openNewSegmentOnly(int rideId) async {
    final now = DateTime.now().toUtc();
    _segmentId = await _repo.openSegment(rideId, now);
    _segmentStartedAt = now;
    _accumulator.startNewSegment();
  }

  Future<void> _closeCurrentSegment() async {
    await _positionSub?.cancel();
    _positionSub = null;
    _flushTimer?.cancel();
    _signalTimer?.cancel();
    await _closeSegmentOnly();
  }

  Future<void> _closeSegmentOnly() async {
    await _flush();

    final segmentId = _segmentId;
    final startedAt = _segmentStartedAt;
    if (segmentId != null && startedAt != null) {
      final now = DateTime.now().toUtc();
      await _repo.closeSegment(segmentId, now);
      _elapsedBeforeCurrentSegment += now.difference(startedAt);
    }
    _segmentId = null;
    _segmentStartedAt = null;
  }

  void _watchSignal() {
    _signalTimer?.cancel();
    _signalTimer = Timer(_signalTimeout, () {
      state = state.copyWith(clearSpeed: true, clearAccuracy: true);
    });
  }

  void _onPoint(GPSTrackPoint p) {
    _watchSignal();
    state = state.copyWith(
      currentSpeedMps: p.speedMps,
      gpsAccuracy: p.accuracyMeters,
      locationError: false,
    );

    if (!_filter.accepts(p)) {
      _registerBadSignal();
      return;
    }

    if (state.status == RecorderStatus.autoPaused) {
      _registerGoodSignal();
      return;
    }
    if (state.status != RecorderStatus.recording) return;

    final outcome = _accumulator.addPoint(p);
    if (outcome == PointOutcome.rejectedImplausible) {
      _registerBadSignal();
      return;
    }

    _registerGoodSignal();
    if (outcome == PointOutcome.ignoredStationary) return;
    _pendingPoints.add(p);

    final position = LatLng(p.lat, p.lon);
    final updatedTrack = [...state.trackPoints, position];

    final stats = _accumulator.stats;
    state = state.copyWith(
      distanceMeters: stats.distanceMeters,
      movingTime: stats.movingTime,
      avgSpeedMps: stats.avgSpeedMps,
      maxSpeedMps: stats.maxSpeedMps,
      trackPoints: updatedTrack,
      currentPosition: position,
    );
  }

  void _registerBadSignal() {
    _goodSince = null;
    if (state.status != RecorderStatus.recording) return;
    _badSince ??= DateTime.now();
    if (DateTime.now().difference(_badSince!) >= _autoPauseAfter) {
      _badSince = null;
      _autoPause();
    }
  }

  void _registerGoodSignal() {
    _badSince = null;
    if (state.status != RecorderStatus.autoPaused) return;
    _goodSince ??= DateTime.now();
    if (DateTime.now().difference(_goodSince!) >= _autoResumeAfter) {
      _goodSince = null;
      _autoResume();
    }
  }

  Future<void> _autoPause() async {
    await _closeSegmentOnly();
    _tickTimer?.cancel();
    state = state.copyWith(status: RecorderStatus.autoPaused);
  }

  Future<void> _autoResume() async {
    if (state.status != RecorderStatus.autoPaused) return;
    state = state.copyWith(status: RecorderStatus.recording);
    await _openNewSegmentOnly(state.rideId!);
    _tickTimer = Timer.periodic(_tickInterval, (_) => _tick());
  }

  void _tick() {
    final startedAt = _segmentStartedAt;
    if (startedAt == null) return;
    final now = DateTime.now().toUtc();
    state = state.copyWith(
      elapsedTime: _elapsedBeforeCurrentSegment + now.difference(startedAt),
    );
  }

  Future<void> _flush() async {
    if (_pendingPoints.isEmpty) return;
    final rideId = state.rideId;
    final segmentId = _segmentId;
    if (rideId == null || segmentId == null) return;

    final toSave = List<GPSTrackPoint>.from(_pendingPoints);
    _pendingPoints.clear();
    await _repo.insertPoints(rideId, segmentId, toSave);
  }

  void _resetLocalState() {
    _accumulator.startNewSegment();
    _pendingPoints.clear();
    _elapsedBeforeCurrentSegment = Duration.zero;
    _badSince = null;
    _goodSince = null;
    state = const RecorderState();
  }

  Future<void> _cancelAll() async {
    await _positionSub?.cancel();
    _flushTimer?.cancel();
    _tickTimer?.cancel();
    _signalTimer?.cancel();
  }
}
