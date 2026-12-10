import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/l10n/app_localizations_en.dart';

void main() {
  final t = AppLocalizationsEn();

  test('altitude is shown in whole metres or feet', () {
    expect(UnitSystem.metric.formatAltitude(187.6, t), '188\u00a0m');
    expect(UnitSystem.imperial.formatAltitude(100, t), '328\u00a0ft');
  });
}
