import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/features/achievements/widgets/achievements_view.dart';
import 'package:pedali/features/home/providers/navigation_provider.dart';
import 'package:pedali/features/stats/widgets/stats_view.dart';
import 'package:pedali/l10n/app_localizations.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final view = ref.watch(progressViewProvider);
    final side = koloSidePadding(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: KoloAppBar(title: t.navProgress),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: side,
              vertical: KoloSpace.sm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ProgressView>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ProgressView.stats,
                    label: Text(t.statsTitle),
                  ),
                  ButtonSegment(
                    value: ProgressView.achievements,
                    label: Text(t.achievementsTitle),
                  ),
                ],
                selected: {view},
                onSelectionChanged: (s) =>
                    ref.read(progressViewProvider.notifier).select(s.first),
              ),
            ),
          ),
          Expanded(
            child: switch (view) {
              ProgressView.stats => const StatsView(),
              ProgressView.achievements => const AchievementsView(),
            },
          ),
        ],
      ),
    );
  }
}
