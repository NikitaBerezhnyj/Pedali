import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/features/map/domain/route_color_mode.dart';
import 'package:pedali/features/map/providers/route_color_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the mode cycles through all three when the route has altitude', () {
    var mode = RouteColorMode.brand;
    final seen = <RouteColorMode>[];
    for (var i = 0; i < 3; i++) {
      mode = mode.next(hasAltitude: true);
      seen.add(mode);
    }

    expect(seen, [
      RouteColorMode.speed,
      RouteColorMode.altitude,
      RouteColorMode.brand,
    ]);
  });

  test('a route without altitude skips the altitude mode', () {
    expect(RouteColorMode.speed.next(hasAltitude: false), RouteColorMode.brand);
    expect(
      RouteColorMode.altitude.forRoute(hasAltitude: false),
      RouteColorMode.speed,
    );
    expect(
      RouteColorMode.altitude.next(hasAltitude: false),
      RouteColorMode.brand,
    );
  });

  Future<ProviderContainer> containerWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('an unknown saved mode falls back to speed', () async {
    final container = await containerWith({'route_color_mode': 'gone'});

    expect(container.read(routeColorModeProvider), RouteColorMode.speed);
  });

  test('the chosen mode is saved', () async {
    final container = await containerWith({});

    await container
        .read(routeColorModeProvider.notifier)
        .toggle(hasAltitude: true);

    expect(container.read(routeColorModeProvider), RouteColorMode.altitude);
    expect(
      (await SharedPreferences.getInstance()).getString('route_color_mode'),
      'altitude',
    );
  });
}
