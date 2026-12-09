import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/map/domain/route_color_mode.dart';
import 'package:pedali/features/map/domain/route_point.dart';
import 'package:pedali/features/map/providers/route_color_mode_provider.dart';
import 'package:pedali/features/map/domain/route_color_scale.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';
import 'package:kolo_app/kolo_app.dart';

class RouteLegend extends ConsumerWidget {
  const RouteLegend({super.key, required this.segments});

  final List<List<RoutePoint>> segments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = watchRouteColorMode(ref, segments);
    if (mode == RouteColorMode.brand) return const SizedBox.shrink();

    final scale = mode == RouteColorMode.speed
        ? RouteColorScale.speed(segments)
        : RouteColorScale.altitude(segments);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);
    String format(double value) => mode == RouteColorMode.speed
        ? units.formatSpeed(value, t)
        : units.formatAltitude(value, t);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: cs.onSurface,
      fontWeight: FontWeight.w600,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KoloSpace.md,
        vertical: KoloSpace.sm,
      ),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.92),
        borderRadius: KoloRadius.inner,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(format(scale.min), style: labelStyle),
          const SizedBox(width: KoloSpace.sm),
          Container(
            width: 56,
            height: 6,
            decoration: BoxDecoration(
              borderRadius: KoloRadius.mark,
              gradient: LinearGradient(colors: scale.palette),
            ),
          ),
          const SizedBox(width: KoloSpace.sm),
          Text(format(scale.max), style: labelStyle),
        ],
      ),
    );
  }
}
