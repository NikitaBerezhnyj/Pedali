import 'package:pedali/app/app.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/core/utils/format.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/achievements/domain/newly_unlocked_achievements.dart';
import 'package:pedali/features/achievements/screens/achievement_unlock_screen.dart';
import 'package:pedali/features/achievements/screens/achievements_screen.dart';
import 'package:pedali/features/recording/providers/recorder_controller_provider.dart';
import 'package:pedali/features/recording/screens/recording_screen.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:pedali/features/rides/providers/ride_repository_provider.dart';
import 'package:pedali/features/rides/screens/ride_detail_screen.dart';
import 'package:pedali/features/rides/widgets/active_ride_banner.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/features/settings/screens/settings_screen.dart';
import 'package:pedali/features/stats/screens/stats_screen.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RideListScreen extends ConsumerStatefulWidget {
  const RideListScreen({super.key});

  @override
  ConsumerState<RideListScreen> createState() => _RideListScreenState();
}

class _RideListScreenState extends ConsumerState<RideListScreen> {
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
      builder: (ctx) => AlertDialog(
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

  Future<void> _openStats() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const StatsScreen()),
  );

  Future<void> _openSettings() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SettingsScreen()),
  );

  Future<void> _openAchievements() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AchievementsScreen()),
  );

  Future<void> _openRecording() async {
    final t = AppLocalizations.of(context)!;
    final controller = ref.read(recorderControllerProvider.notifier);

    if (!ref.read(recorderControllerProvider).isActive) {
      final granted = await controller.start(
        notificationText: t.recordingNotificationText,
      );
      if (!mounted) return;

      if (!granted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.locationAccessError)));
        return;
      }

      if (!ref.read(recorderControllerProvider).isActive) return;
    }

    await _showRecording();
  }

  Future<void> _showRecording() async {
    final rideId = await Navigator.push<int>(
      context,
      MaterialPageRoute<int>(builder: (_) => const RecordingScreen()),
    );

    ref.invalidate(finishedRidesProvider);

    if (rideId == null || !mounted) return;

    final rides = await ref.read(rideRepositoryProvider).getFinishedRides();
    final unlocked = newlyUnlockedAchievements(rides, rideId);

    if (unlocked.isEmpty || !mounted) return;

    await Navigator.push(context, achievementUnlockRoute(unlocked));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);
    final recording = ref.watch(
      recorderControllerProvider.select((s) => s.isActive),
    );

    return Scaffold(
      appBar: KoloAppBar(
        title: 'Pedali',
        mark: const KoloMark(
          PedaliApp.icon,
          size: 32,
          filled: true,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events_rounded),
            tooltip: t.achievementsTitle,
            onPressed: _openAchievements,
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: t.statistics,
            onPressed: _openStats,
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: KoloLocalizations.of(context).settingsTitle,
            onPressed: _openSettings,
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
              data: (rides) {
                if (rides.isEmpty) {
                  return KoloEmptyState(
                    icon: Icons.directions_bike_rounded,
                    title: t.rideListEmptyTitle,
                    message: t.rideListEmptyDescription,
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: koloSidePadding(
                      MediaQuery.sizeOf(context).width,
                    ),
                    vertical: KoloSpace.md,
                  ),
                  itemCount: rides.length,
                  itemBuilder: (context, i) {
                    final ride = rides[i];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: KoloSpace.sm),
                      child: Card(
                        child: ListTile(
                          title: Text(
                            units.formatDistance(ride.distanceMeters, t),
                            style: theme.textTheme.titleLarge,
                          ),
                          subtitle: Text(
                            '${formatStartedAt(ride.startedAt, locale: t.localeName)} • '
                            '${formatDuration(Duration(milliseconds: ride.movingTimeMs), t)} • '
                            '${units.formatSpeed(ride.avgSpeedMps, t)}',
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: cs.onSurfaceVariant,
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RideDetailScreen(rideId: ride.id),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: KoloBottomAction(
        icon: Icons.directions_bike_rounded,
        label: recording ? t.continueRide : t.startRide,
        onPressed: _openRecording,
      ),
    );
  }
}
