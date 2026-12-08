import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/features/achievements/domain/achievement.dart';
import 'package:pedali/features/achievements/providers/achievements_provider.dart';
import 'package:pedali/features/achievements/widgets/achievement_share.dart';
import 'package:pedali/features/achievements/widgets/achievement_ui.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: KoloAppBar(title: t.achievementsTitle),
      body: KoloAsyncView(
        value: ref.watch(achievementsProvider),
        loading: const KoloListSkeleton(),
        errorMessage: t.ridesLoadError,
        onRetry: () => ref.invalidate(finishedRidesProvider),
        data: (achievements) => ListView(
          padding: EdgeInsets.symmetric(
            horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
            vertical: KoloSpace.md,
          ),
          children: [
            for (final metric in AchievementMetric.values)
              Padding(
                padding: const EdgeInsets.only(bottom: KoloSpace.md),
                child: KoloAchievementSection(
                  title: metric.title(t),
                  achievements: [
                    for (final a in achievements)
                      if (a.metric == metric) a.card(t),
                  ],
                  onShare: (a) => openAchievementShare(context, a),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
