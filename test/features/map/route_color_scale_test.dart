import 'package:flutter_test/flutter_test.dart';
import 'package:pedali/features/map/domain/route_color_scale.dart';

void main() {
  const palette = RouteColorScale.speedPalette;

  test('the ends of the range take the ends of the palette', () {
    final scale = RouteColorScale.fromValues([
      for (var i = 0; i <= 100; i++) i.toDouble(),
    ], palette);

    expect(scale.colorAt(scale.min), palette.first);
    expect(scale.colorAt(scale.max), palette.last);
    expect(scale.colorAt(-50), palette.first);
    expect(scale.colorAt(500), palette.last);
  });

  test('outliers are cut off by the percentiles', () {
    final scale = RouteColorScale.fromValues([
      for (var i = 0; i < 99; i++) 10.0,
      1000,
    ], palette);

    expect(scale.max, 10);
  });

  test('a flat or empty range gets the middle colour', () {
    final flat = RouteColorScale.fromValues([5, 5, 5], palette);
    final empty = RouteColorScale.fromValues([], palette);

    expect(flat.colorAt(5), palette[2]);
    expect(empty.colorAt(0), palette[2]);
  });
}
