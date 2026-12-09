import 'package:kolo_app/kolo_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/features/map/domain/route_color_mode.dart';
import 'package:pedali/features/map/domain/route_point.dart';

class RouteColorModeNotifier extends Notifier<RouteColorMode> {
  static const _key = 'route_color_mode';

  @override
  RouteColorMode build() {
    final prefs = ref.read(sharedPrefsProvider);
    final saved = prefs.getString(_key);

    return RouteColorMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => RouteColorMode.speed,
    );
  }

  Future<void> toggle({required bool hasAltitude}) async {
    final next = state.next(hasAltitude: hasAltitude);

    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setString(_key, next.name);
    state = next;
  }
}

RouteColorMode watchRouteColorMode(
  WidgetRef ref,
  List<List<RoutePoint>> segments,
) => ref
    .watch(routeColorModeProvider)
    .forRoute(hasAltitude: segments.hasAltitude);

final routeColorModeProvider =
    NotifierProvider<RouteColorModeNotifier, RouteColorMode>(
      RouteColorModeNotifier.new,
    );
