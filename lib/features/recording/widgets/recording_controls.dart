import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:pedali/core/widgets/app_circle_button.dart';
import 'package:pedali/features/recording/domain/recorder_state.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RecordingControls extends StatelessWidget {
  const RecordingControls({
    super.key,
    required this.status,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  final RecorderStatus status;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final stop = AppCircleButton(
      icon: Icons.stop_rounded,
      variant: AppCircleButtonVariant.destructive,
      tooltip: t.finish,
      onPressed: onStop,
    );

    switch (status) {
      case RecorderStatus.recording:
        return Row(
          children: [
            AppCircleButton(
              icon: Icons.pause_rounded,
              variant: AppCircleButtonVariant.tonal,
              tooltip: t.pause,
              onPressed: onPause,
            ),
            const SizedBox(width: KoloSpace.sm),
            stop,
          ],
        );

      case RecorderStatus.paused:
        return Row(
          children: [
            AppCircleButton(
              icon: Icons.play_arrow_rounded,
              variant: AppCircleButtonVariant.tonal,
              tooltip: t.resume,
              onPressed: onResume,
            ),
            const SizedBox(width: KoloSpace.sm),
            stop,
          ],
        );

      case RecorderStatus.autoPaused:
        return stop;

      default:
        return const SizedBox.shrink();
    }
  }
}
