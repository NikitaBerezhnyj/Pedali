import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedali/core/widgets/app_circle_button.dart';
import 'package:pedali/features/map/domain/route_color_mode.dart';
import 'package:pedali/features/map/domain/route_point.dart';
import 'package:pedali/features/map/providers/route_color_mode_provider.dart';
import 'package:pedali/features/map/domain/route_color_scale.dart';
import 'package:pedali/features/map/widgets/app_tile_layer.dart';
import 'package:pedali/features/map/widgets/route_color_mode_button.dart';
import 'package:pedali/features/map/widgets/route_endpoints_layer.dart';
import 'package:pedali/features/map/widgets/route_legend.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RoutePolylineLayer extends StatelessWidget {
  const RoutePolylineLayer({super.key, required this.segments});

  final List<List<LatLng>> segments;

  @override
  Widget build(BuildContext context) {
    final color = context.koloColors.seed;

    return PolylineLayer(
      polylines: segments
          .where((s) => s.length > 1)
          .map(
            (s) => Polyline(
              points: s,
              strokeWidth: 5,
              color: color,
              borderStrokeWidth: 1.5,
              borderColor: Colors.white,
            ),
          )
          .toList(),
    );
  }
}

class GradientPolylineLayer extends StatelessWidget {
  const GradientPolylineLayer({
    super.key,
    required this.segments,
    required this.colorOf,
  });

  final List<List<RoutePoint>> segments;
  final Color Function(RoutePoint point) colorOf;

  @override
  Widget build(BuildContext context) {
    return PolylineLayer(
      polylines: segments
          .where((s) => s.length > 1)
          .map(
            (s) => Polyline(
              points: s.map((p) => p.position).toList(),
              strokeWidth: 5,
              borderStrokeWidth: 1.5,
              borderColor: Colors.white,
              gradientColors: s.map(colorOf).toList(),
            ),
          )
          .toList(),
    );
  }
}

class RouteColorLayer extends ConsumerWidget {
  const RouteColorLayer({super.key, required this.segments});

  final List<List<RoutePoint>> segments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (watchRouteColorMode(ref, segments)) {
      RouteColorMode.speed => () {
        final scale = RouteColorScale.speed(segments);
        return GradientPolylineLayer(
          segments: segments,
          colorOf: (p) => scale.colorAt(p.speedMps),
        );
      }(),
      RouteColorMode.altitude => () {
        final scale = RouteColorScale.altitude(segments);
        return GradientPolylineLayer(
          segments: segments,
          colorOf: (p) => scale.colorAt(p.altitudeMeters ?? scale.min),
        );
      }(),
      RouteColorMode.brand => RoutePolylineLayer(segments: segments.positions),
    };
  }
}

class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.segments,
    this.height = defaultHeight,
    this.onExpand,
    this.fitPadding = const EdgeInsets.fromLTRB(32, 32, 76, 64),
  });

  static const double defaultHeight = 300;

  final List<List<RoutePoint>> segments;
  final double height;
  final VoidCallback? onExpand;
  final EdgeInsets fitPadding;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final positions = segments.positions;
    final points = positions.expand((s) => s).toList();
    final theme = Theme.of(context);

    if (points.length < 2) {
      return Container(
        constraints: BoxConstraints(minHeight: height),
        decoration: BoxDecoration(
          borderRadius: KoloRadius.container,
          color: theme.colorScheme.surfaceContainerHigh,
        ),
        child: KoloEmptyState(
          icon: Icons.route_rounded,
          title: t.routeNotVisibleTitle,
          message: t.routeNotVisibleDescription,
        ),
      );
    }

    return _buildMap(context, points);
  }

  Widget _buildMap(BuildContext context, List<LatLng> points) {
    final t = AppLocalizations.of(context)!;

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: KoloRadius.container,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCameraFit: CameraFit.bounds(
                  bounds: LatLngBounds.fromPoints(points),
                  padding: fitPadding,
                  maxZoom: 17,
                ),
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                const AppTileLayer(),
                RouteColorLayer(segments: segments),
                RouteEndpointsLayer(segments: segments.positions),
                const AppMapAttribution(),
              ],
            ),

            // Stops short of the attribution button in the other corner.
            Positioned(
              left: 12,
              right: 56,
              bottom: 12,
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: RouteLegend(segments: segments),
                ),
              ),
            ),

            if (onExpand != null)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: onExpand,
                ),
              ),

            Positioned(
              top: 12,
              right: 12,
              child: Column(
                children: [
                  if (onExpand != null) ...[
                    AppCircleButton(
                      icon: Icons.open_in_full_rounded,
                      tooltip: t.openFullMap,
                      onPressed: onExpand,
                    ),
                    const SizedBox(height: KoloSpace.sm),
                  ],
                  RouteColorModeButton(segments: segments),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
