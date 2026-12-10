// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get mapStyleLabel => 'Style de carte';

  @override
  String get unitsLabel => 'Unités';

  @override
  String get kilometersLabel => 'Kilomètres';

  @override
  String get milesLabel => 'Milles';

  @override
  String get keepScreenOnLabel =>
      'Garder l’écran allumé pendant l’enregistrement';

  @override
  String get keepScreenOnDescription => 'Consomme davantage de batterie';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get statsEmptyTitle => 'Vos records apparaîtront ici';

  @override
  String get statsEmptyDescription =>
      'Enregistrez votre première sortie pour commencer à suivre vos statistiques.';

  @override
  String get recordsTitle => 'Records';

  @override
  String get longestRideLabel => 'Sortie la plus longue';

  @override
  String get fastestRideLabel => 'Sortie la plus rapide';

  @override
  String get longestRideByTimeLabel => 'Sortie la plus longue en durée';

  @override
  String get monthlyStatsTitle => 'Par mois';

  @override
  String get monthlyStatsErrorTitle => 'Impossible de charger les statistiques';

  @override
  String get monthlyStatsEmpty => 'Aucune donnée pour le moment';

  @override
  String monthlyStatsSubtitle(int rideCount, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      rideCount,
      locale: localeName,
      other: '$rideCount sorties',
      one: '$rideCount sortie',
      zero: 'Aucune sortie',
    );
    return '$_temp0 • $duration';
  }

  @override
  String get shareRideTitle => 'Partager la sortie';

  @override
  String get shareMovingTimeLabel => 'TEMPS EN MOUVEMENT';

  @override
  String get shareAvgSpeedLabel => 'VIT. MOYENNE';

  @override
  String get shareMaxSpeedLabel => 'VIT. MAXIMALE';

  @override
  String get shareElevationGainLabel => 'DÉNIVELÉ +';

  @override
  String get finishRideTitle => 'Terminer la sortie ?';

  @override
  String get finishRideMessage =>
      'L’enregistrement s’arrêtera et la sortie sera enregistrée.';

  @override
  String get finishRideConfirm => 'Terminer';

  @override
  String get shortRideTitle => 'Sortie très courte';

  @override
  String get shortRideMessage => 'La sauvegarder quand même ?';

  @override
  String get saveRide => 'Enregistrer';

  @override
  String get discardRide => 'Supprimer';

  @override
  String get myLocation => 'Ma position';

  @override
  String get gpsUnstable => 'GPS instable — enregistrement en pause';

  @override
  String get gpsSearching => 'GPS : recherche du signal';

  @override
  String get locationLost =>
      'Aucune donnée de position. Vérifiez que la localisation est activée. Sinon, mettez en pause puis reprenez.';

  @override
  String gpsAccuracy(int accuracy) {
    return 'GPS : ±$accuracy m';
  }

  @override
  String get finish => 'Terminer';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get distance => 'distance';

  @override
  String get movingTime => 'Temps en mouvement';

  @override
  String get elapsedTime => 'Temps total';

  @override
  String get averageSpeedShort => 'Vit. moyenne';

  @override
  String get maximumShort => 'Max.';

  @override
  String get deleteRideTitle => 'Supprimer la sortie ?';

  @override
  String get deleteRideMessage =>
      'La sortie et son itinéraire seront définitivement supprimés.';

  @override
  String get rideDetailsTitle => 'Détails de la sortie';

  @override
  String get rideLoadError => 'Impossible de charger la sortie';

  @override
  String get rideNotFoundTitle => 'Sortie introuvable';

  @override
  String get rideNotFoundDescription => 'Elle a peut-être déjà été supprimée.';

  @override
  String get routeLoadError => 'Impossible de charger l’itinéraire';

  @override
  String get achievements => 'Succès';

  @override
  String get longestRideAchievement => 'Sortie la plus longue';

  @override
  String get highestAverageSpeedAchievement => 'Vitesse moyenne la plus élevée';

  @override
  String get longestMovingTimeAchievement => 'Temps en mouvement le plus long';

  @override
  String get stats => 'Statistiques';

  @override
  String get totalTime => 'Temps total';

  @override
  String get averageSpeed => 'Vitesse moyenne';

  @override
  String get maximumSpeed => 'Vitesse maximale';

  @override
  String get elevationGain => 'Dénivelé positif';

  @override
  String get unfinishedRideTitle => 'Sortie inachevée';

  @override
  String unfinishedRideMessage(String ago, String distance) {
    return 'Il semble que l’application se soit fermée pendant l’enregistrement.\n\nCommencée $ago · $distance\n\nVoulez-vous continuer cette sortie ou supprimer l’enregistrement ?';
  }

  @override
  String get continueLabel => 'Continuer';

  @override
  String startedDaysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String startedHoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      one: 'il y a $count heure',
    );
    return '$_temp0';
  }

  @override
  String startedMinutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      one: 'il y a $count minute',
    );
    return '$_temp0';
  }

  @override
  String get startedJustNow => 'à l’instant';

  @override
  String get statistics => 'Statistiques';

  @override
  String get rideListEmptyTitle => 'À vélo !';

  @override
  String get rideListEmptyDescription =>
      'Enregistrez votre première sortie et elle apparaîtra ici.';

  @override
  String get startRide => 'Commencer la sortie';

  @override
  String get routeNotVisibleTitle => 'Itinéraire indisponible';

  @override
  String get routeNotVisibleDescription =>
      'Il n’y a pas assez de points GPS dans cette sortie pour afficher l’itinéraire.';

  @override
  String get close => 'Fermer';

  @override
  String get showFullRoute => 'Afficher tout l’itinéraire';

  @override
  String get ridesLoadError => 'Impossible de charger les sorties';

  @override
  String get hourShort => ' h';

  @override
  String get minuteShort => ' min';

  @override
  String get secondShort => ' s';

  @override
  String get kilometerUnit => 'km';

  @override
  String get mileUnit => 'mi';

  @override
  String get meterUnit => 'm';

  @override
  String get footUnit => 'pi';

  @override
  String get kilometersPerHourUnit => 'km/h';

  @override
  String get milesPerHourUnit => 'mph';

  @override
  String get mapStyleCycling => 'Vélo';

  @override
  String get mapStyleTerrain => 'Relief';

  @override
  String get mapStyleSatellite => 'Satellite';

  @override
  String get achievementsTitle => 'Succès';

  @override
  String get achievementSectionRideDistance => 'Distance par sortie';

  @override
  String get achievementSectionTotalDistance => 'Distance totale';

  @override
  String get achievementSectionRideCount => 'Nombre de sorties';

  @override
  String get achievementSectionMaxSpeed => 'Vitesse maximale';

  @override
  String get achievementSectionRideDuration => 'Temps en mouvement par sortie';

  @override
  String achievementLabelKm(Object n) {
    return '$n km';
  }

  @override
  String achievementLabelKmh(Object n) {
    return '$n km/h';
  }

  @override
  String achievementLabelHours(Object n) {
    return '$n h';
  }

  @override
  String achievementLabelRides(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sorties',
      one: '$count sortie',
    );
    return '$_temp0';
  }

  @override
  String achievementDescRideDistance(Object n) {
    return 'Parcourez $n km en une seule sortie';
  }

  @override
  String achievementDescTotalDistance(Object n) {
    return 'Parcourez $n km au total';
  }

  @override
  String achievementDescRideCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sorties',
      one: '$count sortie',
    );
    return 'Terminez $_temp0';
  }

  @override
  String achievementDescMaxSpeed(Object n) {
    return 'Atteignez $n km/h';
  }

  @override
  String achievementDescRideDuration(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '$count heure',
    );
    return 'Roulez pendant $_temp0 en une seule sortie';
  }

  @override
  String get achievementSectionRideElevation => 'Dénivelé en une sortie';

  @override
  String achievementLabelMeters(Object n) {
    return '$n m';
  }

  @override
  String achievementDescRideElevation(Object n) {
    return 'Grimpez $n m en une seule sortie';
  }

  @override
  String achievementProgress(Object current, Object target) {
    return '$current / $target';
  }

  @override
  String get shareAchievementTitle => 'Partager le succès';

  @override
  String get recordLongestDistance => 'Plus longue en distance';

  @override
  String get recordLongestTime => 'Plus longue en durée';

  @override
  String get recordHighestAvgSpeed => 'Vitesse moyenne la plus élevée';

  @override
  String get recordHighestMaxSpeed => 'Vitesse maximale la plus élevée';

  @override
  String get recordBiggestClimb => 'Plus fort dénivelé';

  @override
  String get continueRide => 'Reprendre la sortie';

  @override
  String get rideInProgress => 'Sortie en cours';

  @override
  String get ridePaused => 'Sortie en pause';

  @override
  String get recordingNotificationText => 'Enregistrement de la sortie';

  @override
  String get locationServiceOff => 'La localisation est désactivée.';

  @override
  String get locationDenied => 'Pedali n’a pas accès à votre position.';

  @override
  String get routeColorSpeedTooltip => 'Colorer selon la vitesse';

  @override
  String get routeColorAltitudeTooltip => 'Colorer selon l’altitude';

  @override
  String get routeColorBrandTooltip => 'Tracé unicolore';

  @override
  String get navHome => 'Accueil';

  @override
  String get navRides => 'Sorties';

  @override
  String get navProgress => 'Progrès';

  @override
  String get lastRideTitle => 'Dernière sortie';

  @override
  String distanceThisMonth(String unit) {
    return '$unit ce mois-ci';
  }

  @override
  String rideCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sorties',
      one: 'Sortie',
    );
    return '$_temp0';
  }

  @override
  String get openFullMap => 'Ouvrir la carte en grand';
}
