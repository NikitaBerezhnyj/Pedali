// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get mapStyleLabel => 'Estilo del mapa';

  @override
  String get unitsLabel => 'Unidades';

  @override
  String get kilometersLabel => 'Kilómetros';

  @override
  String get milesLabel => 'Millas';

  @override
  String get keepScreenOnLabel =>
      'Mantener la pantalla encendida durante la grabación';

  @override
  String get keepScreenOnDescription => 'Consume más batería';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get statsEmptyTitle => 'Tus récords aparecerán aquí';

  @override
  String get statsEmptyDescription =>
      'Registra tu primera salida para empezar a consultar tus estadísticas.';

  @override
  String get recordsTitle => 'Récords';

  @override
  String get longestRideLabel => 'Salida más larga';

  @override
  String get fastestRideLabel => 'Salida más rápida';

  @override
  String get longestRideByTimeLabel => 'Salida de mayor duración';

  @override
  String get monthlyStatsTitle => 'Por mes';

  @override
  String get monthlyStatsErrorTitle => 'No se pudieron cargar las estadísticas';

  @override
  String get monthlyStatsEmpty => 'Todavía no hay datos';

  @override
  String monthlyStatsSubtitle(int rideCount, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      rideCount,
      locale: localeName,
      other: '$rideCount salidas',
      one: '$rideCount salida',
      zero: 'Ninguna salida',
    );
    return '$_temp0 • $duration';
  }

  @override
  String get shareRideTitle => 'Compartir salida';

  @override
  String get shareMovingTimeLabel => 'TIEMPO EN MOVIMIENTO';

  @override
  String get shareAvgSpeedLabel => 'VEL. MEDIA';

  @override
  String get shareMaxSpeedLabel => 'VEL. MÁXIMA';

  @override
  String get shareElevationGainLabel => 'DESNIVEL +';

  @override
  String get finishRideTitle => '¿Finalizar salida?';

  @override
  String get finishRideMessage =>
      'La grabación se detendrá y la salida se guardará.';

  @override
  String get finishRideConfirm => 'Finalizar';

  @override
  String get shortRideTitle => 'Salida muy corta';

  @override
  String get shortRideMessage => '¿Guardarla de todos modos?';

  @override
  String get saveRide => 'Guardar';

  @override
  String get discardRide => 'Eliminar';

  @override
  String get myLocation => 'Mi ubicación';

  @override
  String get gpsUnstable => 'El GPS es inestable — grabación en pausa';

  @override
  String get gpsSearching => 'GPS: buscando señal';

  @override
  String get locationLost =>
      'Sin datos de ubicación. Comprueba que esté activada. Si no vuelve, pausa y reanuda.';

  @override
  String gpsAccuracy(int accuracy) {
    return 'GPS: ±$accuracy m';
  }

  @override
  String get finish => 'Finalizar';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Continuar';

  @override
  String get distance => 'distancia';

  @override
  String get movingTime => 'Tiempo en movimiento';

  @override
  String get elapsedTime => 'Tiempo total';

  @override
  String get averageSpeedShort => 'Vel. media';

  @override
  String get maximumShort => 'Máx.';

  @override
  String get deleteRideTitle => '¿Eliminar salida?';

  @override
  String get deleteRideMessage =>
      'La salida y su ruta se eliminarán permanentemente.';

  @override
  String get rideDetailsTitle => 'Detalles de la salida';

  @override
  String get rideLoadError => 'No se pudo cargar la salida';

  @override
  String get rideNotFoundTitle => 'Salida no encontrada';

  @override
  String get rideNotFoundDescription =>
      'Es posible que ya haya sido eliminada.';

  @override
  String get routeLoadError => 'No se pudo cargar la ruta';

  @override
  String get achievements => 'Logros';

  @override
  String get longestRideAchievement => 'Salida más larga';

  @override
  String get highestAverageSpeedAchievement => 'Mayor velocidad media';

  @override
  String get longestMovingTimeAchievement => 'Mayor tiempo en movimiento';

  @override
  String get stats => 'Estadísticas';

  @override
  String get totalTime => 'Tiempo total';

  @override
  String get averageSpeed => 'Velocidad media';

  @override
  String get maximumSpeed => 'Velocidad máxima';

  @override
  String get elevationGain => 'Desnivel positivo';

  @override
  String get unfinishedRideTitle => 'Salida sin terminar';

  @override
  String unfinishedRideMessage(String ago, String distance) {
    return 'Parece que la aplicación se cerró durante la grabación.\n\nIniciada $ago · $distance\n\n¿Quieres continuar esta salida o eliminar la grabación?';
  }

  @override
  String get continueLabel => 'Continuar';

  @override
  String startedDaysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace $count día',
    );
    return '$_temp0';
  }

  @override
  String startedHoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count horas',
      one: 'hace $count hora',
    );
    return '$_temp0';
  }

  @override
  String startedMinutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count minutos',
      one: 'hace $count minuto',
    );
    return '$_temp0';
  }

  @override
  String get startedJustNow => 'justo ahora';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get rideListEmptyTitle => 'Hora de salir';

  @override
  String get rideListEmptyDescription =>
      'Registra tu primera salida y aparecerá aquí.';

  @override
  String get startRide => 'Comenzar salida';

  @override
  String get routeNotVisibleTitle => 'La ruta aún no está disponible';

  @override
  String get routeNotVisibleDescription =>
      'No hay suficientes puntos GPS en esta salida para mostrar la ruta.';

  @override
  String get close => 'Cerrar';

  @override
  String get showFullRoute => 'Mostrar toda la ruta';

  @override
  String get ridesLoadError => 'No se pudieron cargar las salidas';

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
  String get footUnit => 'ft';

  @override
  String get kilometersPerHourUnit => 'km/h';

  @override
  String get milesPerHourUnit => 'mph';

  @override
  String get mapStyleCycling => 'Ciclismo';

  @override
  String get mapStyleTerrain => 'Relieve';

  @override
  String get mapStyleSatellite => 'Satélite';

  @override
  String get achievementsTitle => 'Logros';

  @override
  String get achievementSectionRideDistance => 'Distancia en un recorrido';

  @override
  String get achievementSectionTotalDistance => 'Distancia total';

  @override
  String get achievementSectionRideCount => 'Número de recorridos';

  @override
  String get achievementSectionMaxSpeed => 'Velocidad máxima';

  @override
  String get achievementSectionRideDuration =>
      'Tiempo en movimiento por recorrido';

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
      other: '$count recorridos',
      one: '$count recorrido',
    );
    return '$_temp0';
  }

  @override
  String achievementDescRideDistance(Object n) {
    return 'Recorre $n km en un solo recorrido';
  }

  @override
  String achievementDescTotalDistance(Object n) {
    return 'Recorre $n km en total';
  }

  @override
  String achievementDescRideCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorridos',
      one: '$count recorrido',
    );
    return 'Completa $_temp0';
  }

  @override
  String achievementDescMaxSpeed(Object n) {
    return 'Alcanza los $n km/h';
  }

  @override
  String achievementDescRideDuration(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '$count hora',
    );
    return 'Pedalea durante $_temp0 en un solo recorrido';
  }

  @override
  String get achievementSectionRideElevation => 'Desnivel en una salida';

  @override
  String achievementLabelMeters(Object n) {
    return '$n m';
  }

  @override
  String achievementDescRideElevation(Object n) {
    return 'Sube $n m en una sola salida';
  }

  @override
  String achievementProgress(Object current, Object target) {
    return '$current / $target';
  }

  @override
  String get shareAchievementTitle => 'Compartir logro';

  @override
  String get recordLongestDistance => 'Más larga por distancia';

  @override
  String get recordLongestTime => 'Más larga por tiempo';

  @override
  String get recordHighestAvgSpeed => 'Mayor velocidad media';

  @override
  String get recordHighestMaxSpeed => 'Mayor velocidad máxima';

  @override
  String get recordBiggestClimb => 'Mayor desnivel';

  @override
  String get continueRide => 'Continuar recorrido';

  @override
  String get rideInProgress => 'Recorrido en curso';

  @override
  String get ridePaused => 'Recorrido en pausa';

  @override
  String get recordingNotificationText => 'Grabando tu recorrido';

  @override
  String get locationServiceOff => 'La ubicación está desactivada.';

  @override
  String get locationDenied => 'Pedali no tiene acceso a tu ubicación.';

  @override
  String get routeColorSpeedTooltip => 'Colorear por velocidad';

  @override
  String get routeColorAltitudeTooltip => 'Colorear por altitud';

  @override
  String get routeColorBrandTooltip => 'Ruta de un solo color';

  @override
  String get navHome => 'Inicio';

  @override
  String get navRides => 'Rutas';

  @override
  String get navProgress => 'Progreso';

  @override
  String get lastRideTitle => 'Última ruta';

  @override
  String distanceThisMonth(String unit) {
    return '$unit este mes';
  }

  @override
  String rideCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rutas',
      one: 'Ruta',
    );
    return '$_temp0';
  }

  @override
  String get openFullMap => 'Abrir el mapa completo';
}
