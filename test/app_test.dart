import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/app/app.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a chosen unit system is kept', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          finishedRidesProvider.overrideWithValue(const AsyncData([])),
        ],
        child: const PedaliApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Time to ride'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Miles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Miles'));
    await tester.pump();

    expect(prefs.getString('units'), 'imperial');
  });
}
