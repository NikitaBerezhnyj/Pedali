import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedali/features/map/domain/map_style.dart';
import 'package:pedali/features/map/providers/map_style_provider.dart';

/// Status bar icons that read over the map tiles, whatever the app theme is.
class MapStatusBar extends ConsumerWidget {
  const MapStatusBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkTiles = ref.watch(mapStyleProvider) == MapStyle.satellite;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: darkTiles ? Brightness.light : Brightness.dark,
        statusBarBrightness: darkTiles ? Brightness.dark : Brightness.light,
      ),
      child: child,
    );
  }
}
