import 'package:pedali/l10n/app_localizations.dart';

enum UnitSystem { metric, imperial }

const metersPerMile = 1609.344;
const feetPerMeter = 3.28084;

extension UnitSystemFormat on UnitSystem {
  bool get _imperial => this == UnitSystem.imperial;

  String distanceValue(double meters) =>
      (meters / (_imperial ? metersPerMile : 1000)).toStringAsFixed(1);

  String distanceUnit(AppLocalizations t) =>
      _imperial ? t.mileUnit : t.kilometerUnit;

  String speedValue(double mps) =>
      (mps * (_imperial ? 2.23694 : 3.6)).toStringAsFixed(1);

  String speedUnit(AppLocalizations t) =>
      _imperial ? t.milesPerHourUnit : t.kilometersPerHourUnit;

  String formatDistance(double meters, AppLocalizations t) =>
      '${distanceValue(meters)}\u00a0${distanceUnit(t)}';

  // Keeps a value and its unit on one line: no break at the space or the slash.
  String formatSpeed(double mps, AppLocalizations t) =>
      '${speedValue(mps)}\u00a0${speedUnit(t).replaceAll('/', '/\u2060')}';

  String formatAltitude(double meters, AppLocalizations t) {
    if (this == UnitSystem.imperial) {
      return '${(meters * feetPerMeter).round()}\u00a0${t.footUnit}';
    }

    return '${meters.round()}\u00a0${t.meterUnit}';
  }
}
