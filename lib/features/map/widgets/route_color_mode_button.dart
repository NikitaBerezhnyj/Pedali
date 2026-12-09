import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/core/widgets/app_circle_button.dart';
import 'package:pedali/features/map/domain/route_color_mode.dart';
import 'package:pedali/features/map/domain/route_point.dart';
import 'package:pedali/features/map/providers/route_color_mode_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RouteColorModeButton extends ConsumerWidget {
  const RouteColorModeButton({super.key, required this.segments});

  final List<List<RoutePoint>> segments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final hasAltitude = segments.hasAltitude;
    final next = watchRouteColorMode(
      ref,
      segments,
    ).next(hasAltitude: hasAltitude);

    return AppCircleButton(
      icon: switch (next) {
        RouteColorMode.brand => Icons.route_rounded,
        RouteColorMode.speed => Icons.speed_rounded,
        RouteColorMode.altitude => Icons.terrain_rounded,
      },
      tooltip: switch (next) {
        RouteColorMode.brand => t.routeColorBrandTooltip,
        RouteColorMode.speed => t.routeColorSpeedTooltip,
        RouteColorMode.altitude => t.routeColorAltitudeTooltip,
      },
      onPressed: () => ref
          .read(routeColorModeProvider.notifier)
          .toggle(hasAltitude: hasAltitude),
    );
  }
}
