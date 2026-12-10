import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/map/domain/route_color_mode.dart';
import 'package:pedali/features/map/domain/route_color_scale.dart';
import 'package:pedali/features/map/domain/route_point.dart';
import 'package:pedali/features/map/providers/route_color_mode_provider.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RouteLegend extends ConsumerWidget {
  const RouteLegend({super.key, required this.segments});

  final List<List<RoutePoint>> segments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = watchRouteColorMode(ref, segments);
    if (mode == RouteColorMode.brand) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);

    final speed = mode == RouteColorMode.speed;
    final scale = speed
        ? RouteColorScale.speed(segments)
        : RouteColorScale.altitude(segments);
    String format(double value) =>
        speed ? units.formatSpeed(value, t) : units.formatAltitude(value, t);
    final min = format(scale.min);
    final max = format(scale.max);
    final labelStyle = theme.textTheme.titleSmall?.copyWith(
      fontFeatures: koloTabularFigures,
    );

    return Semantics(
      label:
          '${speed ? t.routeColorSpeedTooltip : t.routeColorAltitudeTooltip}: '
          '$min – $max',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: KoloSpace.md,
          vertical: KoloSpace.sm,
        ),
        // The same surface and edge as the round buttons over the map.
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          border: Border.all(color: cs.outline),
          borderRadius: KoloRadius.inner,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              Icon(
                speed ? Icons.speed_rounded : Icons.terrain_rounded,
                size: 20,
                color: cs.onSurfaceVariant,
              ),
              const SizedBox(width: KoloSpace.sm),
              Text(min, style: labelStyle),
              const SizedBox(width: KoloSpace.sm),
              Container(
                width: 96,
                height: 10,
                decoration: BoxDecoration(
                  borderRadius: KoloRadius.mark,
                  gradient: LinearGradient(colors: scale.palette),
                ),
              ),
              const SizedBox(width: KoloSpace.sm),
              Text(max, style: labelStyle),
            ],
          ),
        ),
      ),
    );
  }
}
