import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/features/home/providers/navigation_provider.dart';
import 'package:pedali/features/home/screens/home_screen.dart';
import 'package:pedali/features/rides/screens/ride_list_screen.dart';
import 'package:pedali/features/stats/screens/progress_screen.dart';
import 'package:pedali/l10n/app_localizations.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return KoloTabShell(
      selectedIndex: ref.watch(appTabProvider).index,
      onSelected: (i) =>
          ref.read(appTabProvider.notifier).select(AppTab.values[i]),
      tabs: [
        (
          icon: Icons.home_rounded,
          label: t.navHome,
          // Its own messenger keeps a snackbar above the start button.
          screen: const ScaffoldMessenger(child: HomeScreen()),
        ),
        (
          icon: Icons.route_rounded,
          label: t.navRides,
          screen: const RideListScreen(),
        ),
        (
          icon: Icons.bar_chart_rounded,
          label: t.navProgress,
          screen: const ProgressScreen(),
        ),
      ],
    );
  }
}
