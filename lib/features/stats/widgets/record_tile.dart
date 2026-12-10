import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/db/app_database.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/features/rides/domain/ride_records.dart';
import 'package:pedali/features/rides/screens/ride_detail_screen.dart';
import 'package:pedali/features/rides/widgets/record_ui.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RecordTile extends ConsumerWidget {
  const RecordTile({super.key, required this.record, required this.ride});

  final RideRecord record;
  final Ride ride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);

    return ListTile(
      leading: KoloMark(record.icon, size: 40),
      title: Text(record.label(t)),
      subtitle: Text(formatRideDay(ride.startedAt, locale: t.localeName)),
      trailing: Text(
        record.value(ride, units, t),
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontFeatures: koloTabularFigures),
      ),
      onTap: () => Navigator.push(context, RideDetailScreen.route(ride.id)),
    );
  }
}
