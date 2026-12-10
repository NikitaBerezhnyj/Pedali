import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/app/app.dart';
import 'package:pedali/l10n/app_localizations.dart';

class NoRides extends StatelessWidget {
  const NoRides({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return KoloEmptyState(
      icon: PedaliApp.icon,
      title: t.rideListEmptyTitle,
      message: t.rideListEmptyDescription,
    );
  }
}
