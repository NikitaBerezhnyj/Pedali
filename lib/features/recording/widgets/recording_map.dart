import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedali/features/map/widgets/app_tile_layer.dart';
import 'package:pedali/features/map/widgets/position_marker.dart';
import 'package:pedali/features/map/widgets/route_map.dart';
import 'package:pedali/features/recording/widgets/recording_panel.dart';

class RecordingMap extends StatelessWidget {
  const RecordingMap({
    super.key,
    required this.mapController,
    required this.initialPosition,
    required this.trackPoints,
    required this.currentPosition,
    required this.onPositionChanged,
    required this.sheetController,
  });

  final MapController mapController;
  final LatLng initialPosition;
  final List<LatLng> trackPoints;
  final LatLng? currentPosition;
  final void Function(MapCamera camera, bool hasGesture) onPositionChanged;
  final DraggableScrollableController sheetController;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: initialPosition,
        initialZoom: 16,
        onPositionChanged: onPositionChanged,
      ),
      children: [
        const AppTileLayer(),
        RoutePolylineLayer(segments: [trackPoints]),
        if (currentPosition != null)
          PositionMarkerLayer(position: currentPosition!),
        // The licences require it in sight, so it rides above the panel.
        AnimatedBuilder(
          animation: sheetController,
          builder: (context, child) => Padding(
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.sizeOf(context).height *
                  (sheetController.isAttached
                      ? sheetController.size
                      : RecordingPanel.sheetInitial),
            ),
            child: child,
          ),
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: const AppMapAttribution(),
          ),
        ),
      ],
    );
  }
}
