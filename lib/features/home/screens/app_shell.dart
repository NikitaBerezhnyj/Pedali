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
    final tab = ref.watch(appTabProvider);

    final wide = MediaQuery.sizeOf(context).width >= koloMediumWidth;
    final icons = [
      Icons.home_rounded,
      Icons.route_rounded,
      Icons.bar_chart_rounded,
    ];
    final labels = [t.navHome, t.navRides, t.navProgress];
    void select(int i) =>
        ref.read(appTabProvider.notifier).select(AppTab.values[i]);

    final body = IndexedStack(
      index: tab.index,
      children: const [HomeScreen(), RideListScreen(), ProgressScreen()],
    );

    return PopScope(
      canPop: tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) select(AppTab.home.index);
      },
      child: Scaffold(
        body: wide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: tab.index,
                    onDestinationSelected: select,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (var i = 0; i < icons.length; i++)
                        NavigationRailDestination(
                          icon: Icon(icons[i]),
                          label: Text(labels[i]),
                        ),
                    ],
                  ),
                  Expanded(child: body),
                ],
              )
            : body,
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: tab.index,
                onDestinationSelected: select,
                destinations: [
                  for (var i = 0; i < icons.length; i++)
                    NavigationDestination(
                      icon: Icon(icons[i]),
                      label: labels[i],
                    ),
                ],
              ),
      ),
    );
  }
}
