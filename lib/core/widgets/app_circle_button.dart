import 'package:flutter/material.dart';

enum AppCircleButtonVariant { surface, tonal, destructive }

/// A round control of the recording and map screens.
class AppCircleButton extends StatelessWidget {
  const AppCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = AppCircleButtonVariant.surface,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final AppCircleButtonVariant variant;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final (background, foreground, side) = switch (variant) {
      // Flat on a map needs an edge to stay visible over any tile.
      AppCircleButtonVariant.surface => (
        cs.surfaceContainerHigh,
        cs.onSurface,
        BorderSide(color: cs.outline),
      ),
      AppCircleButtonVariant.tonal => (
        cs.secondaryContainer,
        cs.onSecondaryContainer,
        BorderSide.none,
      ),
      AppCircleButtonVariant.destructive => (
        cs.error,
        cs.onError,
        BorderSide.none,
      ),
    };

    return IconButton.filled(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        side: side,
      ),
    );
  }
}
