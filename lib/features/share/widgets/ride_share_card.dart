import 'package:pedali/app/app.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:pedali/features/share/domain/share_card_data.dart';
import 'package:pedali/features/share/widgets/route_painter.dart';
import 'package:pedali/l10n/app_localizations.dart';

class RideShareCard extends StatelessWidget {
  const RideShareCard({super.key, required this.data});

  static const double size = 360;

  final RideShareCardData data;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final brand = koloTheme(
      seed: context.koloColors.seed,
      brightness: Brightness.light,
    ).colorScheme;
    final bg = brand.primary;
    final soft = brand.primaryContainer;
    final t = AppLocalizations.of(context)!;

    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: size,
        height: size,
        child: ColoredBox(
          color: bg,
          child: Padding(
            padding: const EdgeInsets.all(KoloSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(PedaliApp.icon, size: 17, color: bg),
                    ),
                    const SizedBox(width: KoloSpace.sm),
                    Text(
                      'Pedali',
                      style: tt.labelLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      data.date,
                      style: tt.bodySmall?.copyWith(color: soft, fontSize: 12),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: KoloSpace.sm),
                    child: SizedBox.expand(
                      child: CustomPaint(
                        painter: RoutePainter(
                          segments: data.segments,
                          color: Colors.white,
                          startColor: bg,
                          endColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  data.distance,
                  style: tt.displaySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: KoloSpace.md),
                _Stats([
                  _Stat(label: t.shareMovingTimeLabel, value: data.movingTime),
                  _Stat(label: t.shareAvgSpeedLabel, value: data.avgSpeed),
                  _Stat(label: t.shareMaxSpeedLabel, value: data.maxSpeed),
                  if (data.elevationGain != null)
                    _Stat(
                      label: t.shareElevationGainLabel,
                      value: data.elevationGain!,
                    ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three stats fit in a row; a fourth would make the labels collide.
class _Stats extends StatelessWidget {
  const _Stats(this.stats);

  final List<_Stat> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.length <= 3) return Row(children: stats);

    return Column(
      children: [
        Row(children: stats.sublist(0, 2)),
        const SizedBox(height: KoloSpace.md),
        Row(children: stats.sublist(2)),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: tt.labelSmall?.copyWith(
              color: koloTheme(
                seed: context.koloColors.seed,
                brightness: Brightness.light,
              ).colorScheme.primaryContainer,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: KoloSpace.xs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.titleMedium?.copyWith(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
