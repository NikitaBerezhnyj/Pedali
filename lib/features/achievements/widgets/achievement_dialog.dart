import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:pedali/features/achievements/domain/achievement.dart';
import 'package:pedali/features/achievements/widgets/achievement_share.dart';
import 'package:pedali/features/achievements/widgets/achievement_ui.dart';
import 'package:pedali/l10n/app_localizations.dart';

class AchievementDialog extends StatelessWidget {
  const AchievementDialog({super.key, required this.achievement});

  final Achievement achievement;

  void _share(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);

    navigator.pop();
    openAchievementShare(navigator, t, achievement);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final achieved = achievement.achieved;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: KoloSpace.md),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KoloMark(
              achievement.metric.icon,
              size: 80,
              filled: achieved,
              background: achieved ? null : cs.surfaceContainerHighest,
              color: achieved ? null : cs.onSurfaceVariant,
            ),
            const SizedBox(height: KoloSpace.sm),
            Text(
              achievement.label(t),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              achievement.description(t),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: KoloSpace.md),
            if (achieved) ...[
              Text(
                t.achievementCompleted,
                style: theme.textTheme.labelLarge?.copyWith(color: cs.primary),
              ),
              const SizedBox(height: KoloSpace.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: Text(KoloLocalizations.of(context).share),
                ),
              ),
            ] else ...[
              ClipRRect(
                borderRadius: KoloRadius.mark,
                child: LinearProgressIndicator(
                  value: achievement.progress,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: KoloSpace.sm),
              Text(
                achievement.progressText(t),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
