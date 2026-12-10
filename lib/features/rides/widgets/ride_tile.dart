import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/rides/screens/ride_detail_screen.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RideTile extends ConsumerWidget {
  const RideTile({super.key, required this.ride, this.tappable = true});

  final Ride ride;

  /// False inside a card that is itself the tap target.
  final bool tappable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);

    return ListTile(
      title: Text(formatRideDay(ride.startedAt, locale: t.localeName)),
      subtitle: Text(
        '${formatDuration(Duration(milliseconds: ride.movingTimeMs), t)} · '
        '${units.formatSpeed(ride.avgSpeedMps, t)}',
      ),
      trailing: Text(
        units.formatDistance(ride.distanceMeters, t),
        style: theme.textTheme.titleLarge?.copyWith(
          fontFeatures: koloTabularFigures,
        ),
      ),
      onTap: tappable
          ? () => Navigator.push(context, RideDetailScreen.route(ride.id))
          : null,
    );
  }
}
