import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/features/map/domain/elevation_gain.dart';
import 'package:pedali/features/rides/providers/track_points_provider.dart';

final elevationGainProvider = FutureProvider.family<double?, int>(
  (ref, rideId) async =>
      elevationGainMeters(await ref.watch(trackPointsProvider(rideId).future)),
);
