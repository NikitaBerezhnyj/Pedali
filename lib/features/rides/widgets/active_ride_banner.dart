import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/recording/providers/recorder_controller_provider.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class ActiveRideBanner extends ConsumerWidget {
  const ActiveRideBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(recorderControllerProvider);

    if (!s.isActive) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        KoloSpace.md,
        KoloSpace.md,
        KoloSpace.md,
        0,
      ),
      child: Material(
        color: cs.primaryContainer,
        borderRadius: KoloRadius.inner,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(KoloSpace.md),
            child: Row(
              children: [
                KoloMark(
                  s.isRecording
                      ? Icons.directions_bike_rounded
                      : Icons.pause_rounded,
                  size: 36,
                  filled: true,
                ),
                const SizedBox(width: KoloSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.isRecording ? t.rideInProgress : t.ridePaused,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: KoloSpace.xs),
                      Text(
                        '${units.formatDistance(s.distanceMeters, t)} · '
                        '${formatDuration(s.elapsedTime, t)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
