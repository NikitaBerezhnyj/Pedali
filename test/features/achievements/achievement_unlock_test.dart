import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/app/app.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/achievements/domain/achievement.dart';
import 'package:pedali/features/achievements/screens/achievement_unlock_screen.dart';
import 'package:pedali/features/achievements/widgets/achievements_view.dart';
import 'package:pedali/features/home/screens/home_screen.dart';
import 'package:pedali/features/rides/providers/finished_rides_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('view all leads from an unlock to the achievements', (
    tester,
  ) async {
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

    Navigator.of(tester.element(find.byType(HomeScreen))).push(
      achievementUnlockRoute(const [
        Achievement(
          metric: AchievementMetric.rideCount,
          target: 1,
          value: 1,
          units: UnitSystem.metric,
        ),
      ]),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('All achievements'));
    await tester.pumpAndSettle();

    expect(find.byType(AchievementsView), findsOneWidget);
  });
}
