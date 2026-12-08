import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/features/share/widget/achievement_share_card.dart';
import 'package:pedali/features/share/widget/share_card_screen.dart';
import 'package:pedali/l10n/app_localizations.dart';

void openAchievementShare(BuildContext context, KoloAchievement achievement) {
  Navigator.push(
    context,
    ShareCardScreen.route(
      title: AppLocalizations.of(context)!.shareAchievementTitle,
      card: AchievementShareCard(
        icon: achievement.icon,
        label: achievement.title,
        description: achievement.description,
        completedLabel: KoloLocalizations.of(context).achievementCompleted,
      ),
    ),
  );
}
