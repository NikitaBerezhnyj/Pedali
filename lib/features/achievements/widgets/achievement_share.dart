import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:kolo_share/kolo_share.dart';
import 'package:pedali/features/share/widgets/achievement_share_card.dart';
import 'package:pedali/l10n/app_localizations.dart';

void openAchievementShare(BuildContext context, KoloAchievement achievement) {
  final title = AppLocalizations.of(context)!.shareAchievementTitle;
  final card = AchievementShareCard(
    icon: achievement.icon,
    label: achievement.title,
    description: achievement.description,
    completedLabel: KoloLocalizations.of(context).achievementCompleted,
  );

  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => KoloShareCardScreen(
        title: title,
        card: card,
        fileName: 'pedali_achievement',
      ),
    ),
  );
}
