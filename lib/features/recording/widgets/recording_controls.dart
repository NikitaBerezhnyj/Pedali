import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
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

  // Large enough to hit with gloves on a moving bike.
  static const _main = 80.0;
  static const _side = 64.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final stop = AppCircleButton(
      icon: Icons.stop_rounded,
      size: _side,
      variant: AppCircleButtonVariant.destructive,
      tooltip: t.finish,
      onPressed: onStop,
    );

    final toggle = switch (status) {
      RecorderStatus.recording => AppCircleButton(
        icon: Icons.pause_rounded,
        size: _main,
        variant: AppCircleButtonVariant.primary,
        tooltip: t.pause,
        onPressed: onPause,
      ),
      RecorderStatus.paused => AppCircleButton(
        icon: Icons.play_arrow_rounded,
        size: _main,
        variant: AppCircleButtonVariant.primary,
        tooltip: t.resume,
        onPressed: onResume,
      ),
      _ => null,
    };

    if (toggle == null && status != RecorderStatus.autoPaused) {
      return const SizedBox(height: _main);
    }

    // The toggle stays in the middle; the empty box balances the stop button.
    return SizedBox(
      height: _main,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: toggle == null
            ? [stop]
            : [
                const SizedBox(width: _side),
                const SizedBox(width: KoloSpace.lg),
                toggle,
                const SizedBox(width: KoloSpace.lg),
                stop,
              ],
      ),
    );
  }
}
