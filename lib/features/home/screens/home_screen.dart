import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/app/app.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/recording/domain/location_source.dart';
import 'package:pedali/features/recording/providers/location_source_provider.dart';
import 'package:pedali/features/achievements/domain/newly_unlocked_achievements.dart';
import 'package:pedali/features/achievements/screens/achievement_unlock_screen.dart';
import 'package:pedali/features/home/widgets/last_ride_card.dart';
import 'package:pedali/features/home/widgets/month_card.dart';
import 'package:pedali/features/recording/providers/recorder_controller_provider.dart';
import 'package:pedali/features/recording/screens/recording_screen.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:pedali/features/rides/providers/ride_repository_provider.dart';
import 'package:pedali/features/rides/screens/ride_detail_screen.dart';
import 'package:pedali/features/rides/widgets/active_ride_banner.dart';
import 'package:pedali/features/rides/widgets/no_rides.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/features/settings/screens/settings_screen.dart';
import 'package:pedali/l10n/app_localizations.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) => _checkStaleRide());
  }

  Future<void> _checkStaleRide() async {
    if (ref.read(recorderControllerProvider).isActive) return;

    final controller = ref.read(recorderControllerProvider.notifier);

    final stale = await controller.checkForActiveRide();

    if (stale == null || !mounted) return;

    final info = await controller.getStaleRideInfo(stale);

    if (!mounted) return;

    final t = AppLocalizations.of(context)!;
    final units = ref.read(unitsProvider);

    final agoText = _formatAgo(
      DateTime.now().toUtc().difference(info.startedAt),
      t,
    );

    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      // Back would answer null, which reads as "delete".
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(t.unfinishedRideTitle),
          content: Text(
            t.unfinishedRideMessage(
              agoText,
              units.formatDistance(info.distanceMeters, t),
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(KoloLocalizations.of(ctx).delete),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.continueLabel),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;

    if (resume == true) {
      await controller.resumeStaleRide(
        stale,
        notificationText: t.recordingNotificationText,
      );

      if (!mounted) return;

      await _showRecording();
    } else {
      await controller.discardStaleRide(stale);
    }
  }

  String _formatAgo(Duration duration, AppLocalizations t) {
    if (duration.inDays > 0) {
      return t.startedDaysAgo(duration.inDays);
    }

    if (duration.inHours > 0) {
      return t.startedHoursAgo(duration.inHours);
    }

    if (duration.inMinutes > 0) {
      return t.startedMinutesAgo(duration.inMinutes);
    }

    return t.startedJustNow;
  }

  Future<void> _openRecording() async {
    final t = AppLocalizations.of(context)!;
    final controller = ref.read(recorderControllerProvider.notifier);

    if (!ref.read(recorderControllerProvider).isActive) {
      final access = await controller.start(
        notificationText: t.recordingNotificationText,
      );
      if (!mounted) return;

      if (access != LocationAccess.granted) {
        _explainNoLocation(access);
        return;
      }

      if (!ref.read(recorderControllerProvider).isActive) return;
    }

    await _showRecording();
  }

  void _explainNoLocation(LocationAccess access) {
    final t = AppLocalizations.of(context)!;
    final location = ref.read(locationSourceProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          access == LocationAccess.serviceOff
              ? t.locationServiceOff
              : t.locationDenied,
        ),
        persist: false,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: KoloLocalizations.of(context).settingsTitle,
          onPressed: () => location.openSettings(access),
        ),
      ),
    );
  }

  Future<void> _showRecording() async {
    final rideId = await Navigator.push<int>(
      context,
      MaterialPageRoute<int>(builder: (_) => const RecordingScreen()),
    );

    ref.invalidate(finishedRidesProvider);

    if (rideId == null || !mounted) return;

    final rides = await ref.read(rideRepositoryProvider).getFinishedRides();
    final unlocked = newlyUnlockedAchievements(
      rides,
      rideId,
      ref.read(unitsProvider),
    );

    if (!mounted) return;

    final navigator = Navigator.of(context);
    navigator.push(RideDetailScreen.route(rideId));

    // Opens over the summary, so closing it lands on the new ride.
    if (unlocked.isNotEmpty) navigator.push(achievementUnlockRoute(unlocked));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final recording = ref.watch(
      recorderControllerProvider.select((s) => s.isActive),
    );

    return Scaffold(
      appBar: KoloAppBar(
        title: 'Pedali',
        mark: const KoloMark(PedaliApp.icon, size: 32, filled: true),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: KoloLocalizations.of(context).settingsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          ActiveRideBanner(onTap: _openRecording),
          Expanded(
            child: KoloAsyncView(
              value: ref.watch(finishedRidesProvider),
              loading: const KoloListSkeleton(),
              errorMessage: t.ridesLoadError,
              onRetry: () => ref.invalidate(finishedRidesProvider),
              data: (rides) => rides.isEmpty
                  ? const NoRides()
                  : ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: koloSidePadding(
                          MediaQuery.sizeOf(context).width,
                        ),
                        vertical: KoloSpace.md,
                      ),
                      children: [
                        MonthCard(rides: rides),
                        const SizedBox(height: KoloSpace.md),
                        LastRideCard(ride: rides.first),
                      ],
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: KoloBottomAction(
        icon: PedaliApp.icon,
        label: recording ? t.continueRide : t.startRide,
        onPressed: _openRecording,
      ),
    );
  }
}
