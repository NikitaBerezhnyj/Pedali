import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:pedali/core/utils/units.dart';
import 'package:pedali/features/map/domain/map_style.dart';
import 'package:pedali/features/map/providers/map_style_provider.dart';
import 'package:pedali/features/settings/providers/keep_screen_on_provider.dart';
import 'package:pedali/features/settings/providers/units_provider.dart';
import 'package:pedali/l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return KoloSettingsScreen(
      sections: [
        _choices<UnitSystem>(
          title: t.unitsLabel,
          selected: ref.watch(unitsProvider),
          labels: {
            UnitSystem.metric: t.kilometersLabel,
            UnitSystem.imperial: t.milesLabel,
          },
          onSelected: ref.read(unitsProvider.notifier).setUnits,
        ),
        _choices<MapStyle>(
          title: t.mapStyleLabel,
          selected: ref.watch(mapStyleProvider),
          labels: {
            MapStyle.cycling: t.mapStyleCycling,
            MapStyle.terrain: t.mapStyleTerrain,
            MapStyle.satellite: t.mapStyleSatellite,
          },
          onSelected: ref.read(mapStyleProvider.notifier).setStyle,
        ),
        KoloSection(
          children: [
            SwitchListTile(
              title: Text(t.keepScreenOnLabel),
              subtitle: Text(t.keepScreenOnDescription),
              value: ref.watch(keepScreenOnProvider),
              onChanged: ref.read(keepScreenOnProvider.notifier).setEnabled,
            ),
          ],
        ),
      ],
    );
  }

  Widget _choices<T>({
    required String title,
    required T selected,
    required Map<T, String> labels,
    required ValueChanged<T> onSelected,
  }) => KoloSection(
    title: title,
    children: [
      for (final MapEntry(:key, :value) in labels.entries)
        ListTile(
          title: Text(value),
          selected: key == selected,
          trailing: key == selected ? const Icon(Icons.check_rounded) : null,
          onTap: () => onSelected(key),
        ),
    ],
  );
}
