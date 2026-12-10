import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:pedali/l10n/app_localizations.dart';

class GpsStatus extends StatelessWidget {
  const GpsStatus({
    super.key,
    required this.isAutoPaused,
    required this.accuracy,
    required this.locationError,
  });

  final bool isAutoPaused;
  final double? accuracy;
  final bool locationError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;

    if (isAutoPaused || locationError) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(KoloSpace.sm),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: KoloRadius.inner,
        ),
        child: Row(
          children: [
            Icon(Icons.gps_off_rounded, color: cs.onErrorContainer, size: 18),
            const SizedBox(width: KoloSpace.sm),
            Expanded(
              child: Text(
                locationError ? t.locationLost : t.gpsUnstable,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final colors = context.koloColors;
    final good = (accuracy ?? 999) <= 20;

    return Text(
      accuracy == null ? t.gpsSearching : t.gpsAccuracy(accuracy!.round()),
      style: theme.textTheme.bodySmall?.copyWith(
        color: good ? colors.success : colors.warning,
      ),
    );
  }
}
