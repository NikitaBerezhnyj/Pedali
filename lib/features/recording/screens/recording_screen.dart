import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedali/features/map/widgets/map_status_bar.dart';
import 'package:pedali/core/widgets/app_circle_button.dart';
import 'package:pedali/features/recording/domain/recorder_state.dart';
import 'package:pedali/features/recording/providers/recorder_controller_provider.dart';
import 'package:pedali/features/recording/widgets/recording_map.dart';
import 'package:pedali/features/recording/widgets/recording_panel.dart';
import 'package:pedali/features/settings/providers/keep_screen_on_provider.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key});

  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  final _mapController = MapController();
  final _sheetController = DraggableScrollableController();

  bool _followMe = true;

  @override
  void initState() {
    super.initState();

    if (ref.read(keepScreenOnProvider)) {
      WakelockPlus.enable();
    }
  }

  @override
  void dispose() {
    _sheetController.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  void _recenter(LatLng? position) {
    if (position == null) return;

    setState(() => _followMe = true);
    _mapController.move(position, _mapController.camera.zoom);
  }

  Future<void> _confirmStop() async {
    final t = AppLocalizations.of(context)!;

    final confirmed = await showKoloConfirm(
      context,
      title: t.finishRideTitle,
      message: t.finishRideMessage,
      confirmLabel: t.finishRideConfirm,
    );

    if (!confirmed || !mounted) return;

    final controller = ref.read(recorderControllerProvider.notifier);

    await controller.stop();

    if (!mounted) return;

    final rideId = ref.read(recorderControllerProvider).rideId;
    int? savedRideId;

    if (controller.isSavable) {
      savedRideId = rideId;
      controller.acknowledgeSaved();
    } else {
      // Not a confirmation: both answers act, so it cannot be dismissed.
      final keep = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialog) => PopScope(
          canPop: false,
          child: AlertDialog(
            title: Text(t.shortRideTitle),
            content: Text(t.shortRideMessage),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(dialog).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(t.discardRide),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(t.saveRide),
              ),
            ],
          ),
        ),
      );

      if (keep ?? false) {
        savedRideId = rideId;
        controller.acknowledgeSaved();
      } else {
        await controller.discardLastRide();
      }
    }

    if (mounted) {
      Navigator.pop(context, savedRideId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    // Elapsed time ticks every second, so only the panel watches the whole state.
    final saving = ref.watch(
      recorderControllerProvider.select(
        (s) => s.status == RecorderStatus.saving,
      ),
    );
    final c = ref.read(recorderControllerProvider.notifier);

    ref.listen(recorderControllerProvider, (previous, next) {
      if (_followMe && next.currentPosition != null) {
        _mapController.move(next.currentPosition!, _mapController.camera.zoom);
      }
    });

    final screenHeight = MediaQuery.of(context).size.height;
    // Clears the attribution button under it.
    const gapAboveSheet = 56.0;

    return PopScope(
      canPop: !saving,
      child: MapStatusBar(
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final (track, position) = ref.watch(
                    recorderControllerProvider.select(
                      (s) => (s.trackPoints, s.currentPosition),
                    ),
                  );

                  return RecordingMap(
                    mapController: _mapController,
                    sheetController: _sheetController,
                    initialPosition: position ?? const LatLng(50.45, 30.52),
                    trackPoints: track,
                    currentPosition: position,
                    onPositionChanged: (_, hasGesture) {
                      if (hasGesture && _followMe) {
                        setState(() => _followMe = false);
                      }
                    },
                  );
                },
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + KoloSpace.sm,
                left: 12,
                child: AppCircleButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.maybePop(context),
                ),
              ),
              if (!_followMe)
                AnimatedBuilder(
                  animation: _sheetController,
                  builder: (context, child) {
                    final sheetExtent = _sheetController.isAttached
                        ? _sheetController.size
                        : RecordingPanel.sheetInitial;

                    return Positioned(
                      right: 12,
                      bottom: screenHeight * sheetExtent + gapAboveSheet,
                      child: child!,
                    );
                  },
                  child: AppCircleButton(
                    icon: Icons.my_location_rounded,
                    tooltip: t.myLocation,
                    onPressed: () => _recenter(
                      ref.read(recorderControllerProvider).currentPosition,
                    ),
                  ),
                ),
              Consumer(
                builder: (context, ref, _) => RecordingPanel(
                  sheetController: _sheetController,
                  state: ref.watch(recorderControllerProvider),
                  units: ref.watch(unitsProvider),
                  onPause: c.pause,
                  onResume: c.resume,
                  onStop: _confirmStop,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
