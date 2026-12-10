import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:pedali/features/map/widgets/map_status_bar.dart';
import 'package:pedali/core/widgets/app_circle_button.dart';
import 'package:pedali/features/map/domain/route_point.dart';
import 'package:pedali/features/map/widgets/app_tile_layer.dart';
import 'package:pedali/features/map/widgets/route_color_mode_button.dart';
import 'package:pedali/features/map/widgets/route_endpoints_layer.dart';
import 'package:pedali/features/map/widgets/route_map.dart';
import 'package:pedali/features/map/widgets/route_legend.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RouteFullscreenScreen extends StatefulWidget {
  const RouteFullscreenScreen({super.key, required this.segments});

  final List<List<RoutePoint>> segments;

  static Route<void> route(List<List<RoutePoint>> segments) =>
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => RouteFullscreenScreen(segments: segments),
      );

  @override
  State<RouteFullscreenScreen> createState() => _RouteFullscreenScreenState();
}

class _RouteFullscreenScreenState extends State<RouteFullscreenScreen> {
  final _controller = MapController();

  late final CameraFit _fit = CameraFit.bounds(
    bounds: LatLngBounds.fromPoints(
      widget.segments.positions.expand((s) => s).toList(),
    ),
    padding: const EdgeInsets.fromLTRB(32, 96, 32, 64),
    maxZoom: 17,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return MapStatusBar(
      child: Scaffold(
        body: Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCameraFit: _fit,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                const AppTileLayer(),
                RouteColorLayer(segments: widget.segments),
                RouteEndpointsLayer(segments: widget.segments.positions),
                const AppMapAttribution(),
              ],
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(KoloSpace.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCircleButton(
                      icon: Icons.close_rounded,
                      tooltip: t.close,
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppCircleButton(
                          icon: Icons.center_focus_strong_rounded,
                          tooltip: t.showFullRoute,
                          onPressed: () => _controller.fitCamera(_fit),
                        ),
                        const SizedBox(height: KoloSpace.sm),
                        RouteColorModeButton(segments: widget.segments),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 56,
              bottom: 12,
              child: SafeArea(
                child: IgnorePointer(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: RouteLegend(segments: widget.segments),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
