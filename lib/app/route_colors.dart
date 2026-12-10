import 'package:flutter/material.dart';

/// Colors of the two ends of a route.
@immutable
class RouteColors extends ThemeExtension<RouteColors> {
  const RouteColors({required this.start, required this.end});

  factory RouteColors.of(Brightness brightness) => RouteColors(
    // The same in both themes, because map tiles do not follow the theme.
    start: const Color(0xFF616161),
    end: brightness == Brightness.light
        ? const Color(0xFFFF6D00)
        : const Color(0xFFFFB74D),
  );

  final Color start;
  final Color end;

  @override
  RouteColors copyWith({Color? start, Color? end}) =>
      RouteColors(start: start ?? this.start, end: end ?? this.end);

  @override
  RouteColors lerp(RouteColors? other, double t) => other == null
      ? this
      : RouteColors(
          start: Color.lerp(start, other.start, t)!,
          end: Color.lerp(end, other.end, t)!,
        );
}
