import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:pedali/features/achievements/domain/achievement.dart';
import 'package:pedali/features/achievements/widgets/achievement_ui.dart';
import 'package:pedali/l10n/app_localizations.dart';

class AchievementTile extends StatelessWidget {
  const AchievementTile({
    super.key,
    required this.achievement,
    required this.onTap,
  });

  static const double size = 80;

  final Achievement achievement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final achieved = achievement.achieved;

    return SizedBox(
      width: size,
      child: InkWell(
        onTap: onTap,
        borderRadius: KoloRadius.inner,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: KoloSpace.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KoloMark(
                achievement.metric.icon,
                size: size,
                filled: achieved,
                background: achieved ? null : cs.surfaceContainerHighest,
                color: achieved ? null : cs.onSurfaceVariant,
              ),
              const SizedBox(height: KoloSpace.sm),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  achievement.label(t),
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: achieved ? cs.onSurface : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
