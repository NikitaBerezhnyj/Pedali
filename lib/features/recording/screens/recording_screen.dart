import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedali/core/widgets/app_circle_button.dart';
import 'package:pedali/features/recording/domain/recorder_state.dart';
import 'package:pedali/features/recording/providers/recorder_controller_provider.dart';
import 'package:pedali/features/recording/widgets/gps_status.dart';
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
      destructive: true,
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
        builder: (dialog) => AlertDialog(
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

    final s = ref.watch(recorderControllerProvider);
    final c = ref.read(recorderControllerProvider.notifier);
    final units = ref.watch(unitsProvider);

    ref.listen(recorderControllerProvider, (previous, next) {
      if (_followMe && next.currentPosition != null) {
        _mapController.move(next.currentPosition!, _mapController.camera.zoom);
      }
    });

    return PopScope(
      canPop: s.status != RecorderStatus.saving,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RecordingMap(
                    mapController: _mapController,
                    initialPosition:
                        s.currentPosition ?? const LatLng(50.45, 30.52),
                    trackPoints: s.trackPoints,
                    currentPosition: s.currentPosition,
                    onPositionChanged: (position, hasGesture) {
                      if (hasGesture && _followMe) {
                        setState(() => _followMe = false);
                      }
                    },
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.all(KoloSpace.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppCircleButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            onPressed: () => Navigator.maybePop(context),
                          ),
                          const SizedBox(width: KoloSpace.sm),
                          Expanded(
                            child: Align(
                              alignment: Alignment.topRight,
                              child: GpsStatus(
                                isAutoPaused:
                                    s.status == RecorderStatus.autoPaused,
                                accuracy: s.gpsAccuracy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Sits above the map attribution, which must stay reachable.
                  if (!_followMe)
                    Positioned(
                      right: 12,
                      bottom: 56,
                      child: AppCircleButton(
                        icon: Icons.my_location_rounded,
                        tooltip: t.myLocation,
                        onPressed: () => _recenter(s.currentPosition),
                      ),
                    ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.6,
              ),
              child: RecordingPanel(
                state: s,
                units: units,
                onPause: c.pause,
                onResume: c.resume,
                onStop: _confirmStop,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
