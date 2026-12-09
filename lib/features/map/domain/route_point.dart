import 'package:latlong2/latlong.dart';

class RoutePoint {
  const RoutePoint({
    required this.position,
    required this.speedMps,
    this.altitudeMeters,
  });

  final LatLng position;
  final double speedMps;
  final double? altitudeMeters;
}

extension RouteSegments on List<List<RoutePoint>> {
  bool get hasAltitude => any((s) => s.any((p) => p.altitudeMeters != null));

  List<List<LatLng>> get positions =>
      map((s) => s.map((p) => p.position).toList()).toList();
}
