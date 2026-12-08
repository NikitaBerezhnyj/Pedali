import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/app/route_colors.dart';
import 'package:pedali/features/rides/screens/ride_list_screen.dart';
import 'package:pedali/l10n/app_localizations.dart';

class PedaliApp extends StatelessWidget {
  const PedaliApp({super.key});

  static const seed = Color(0xFFEF6C00);
  static const icon = Icons.directions_bike_rounded;

  @override
  Widget build(BuildContext context) => KoloApp(
    title: 'Pedali',
    seed: seed,
    localizationsDelegates: const [AppLocalizations.delegate],
    themeExtensions: (brightness) => [RouteColors.of(brightness)],
    home: const RideListScreen(),
  );
}
