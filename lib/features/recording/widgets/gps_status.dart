import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/l10n/app_localizations.dart';

/// The state of the signal, shown over the map.
class GpsStatus extends StatelessWidget {
  const GpsStatus({
    super.key,
    required this.isAutoPaused,
    required this.accuracy,
  });

  final bool isAutoPaused;
  final double? accuracy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final colors = context.koloColors;
    final good = (accuracy ?? 999) <= 20;

    final (background, foreground, icon, text) = isAutoPaused
        ? (
            cs.errorContainer,
            cs.onErrorContainer,
            Icons.gps_off_rounded,
            t.gpsUnstable,
          )
        : (
            cs.surfaceContainerHigh,
            good ? colors.success : colors.warning,
            good ? Icons.gps_fixed_rounded : Icons.gps_not_fixed_rounded,
            accuracy == null
                ? t.gpsSearching
                : t.gpsAccuracy(accuracy!.round()),
          );

    return Semantics(
      liveRegion: isAutoPaused,
      child: Material(
        color: background,
        borderRadius: KoloRadius.inner,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KoloSpace.md,
              vertical: KoloSpace.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: foreground, size: 18),
                const SizedBox(width: KoloSpace.sm),
                Flexible(
                  child: Text(
                    text,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
