import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/features/achievements/domain/achievement.dart';
import 'package:pedali/features/achievements/widgets/achievement_share.dart';
import 'package:pedali/features/achievements/widgets/achievement_ui.dart';
import 'package:pedali/features/home/providers/navigation_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

Route<void> achievementUnlockRoute(List<Achievement> achievements) =>
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (context) {
        final t = AppLocalizations.of(context)!;
        return KoloAchievementUnlockScreen(
          achievements: [for (final a in achievements) a.card(t)],
          onShare: (a) => openAchievementShare(context, a),
          onViewAll: () {
            final container = ProviderScope.containerOf(context, listen: false);
            container
                .read(progressViewProvider.notifier)
                .select(ProgressView.achievements);
            container.read(appTabProvider.notifier).select(AppTab.progress);
            Navigator.popUntil(context, (route) => route.isFirst);
          },
        );
      },
    );
