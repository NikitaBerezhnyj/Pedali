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

class SpeedLegend extends ConsumerWidget {
  const SpeedLegend({super.key, required this.segments, required this.scale});

  final List<List<RoutePoint>> segments;
  final RouteColorScale scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (watchRouteColorMode(ref, segments) != RouteColorMode.speed) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final units = ref.watch(unitsProvider);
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
          Text(units.formatSpeed(scale.min, t), style: labelStyle),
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
          Text(units.formatSpeed(scale.max, t), style: labelStyle),
        ],
      ),
    );
  }
}
