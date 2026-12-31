import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/kit.dart';
part 'src/pieces.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

Future<void>? _site;

/// Hologram's typeface and its light, once, for a host whose font manifest
/// leaves the look's fonts out to load them on demand, as the docs site does,
/// and the face of its Head-up display.
Future<void> loadHologramSite() => _site ??= Future.wait([
  hologramLoadFonts(),
  warmUpHologram(),
  (FontLoader('B612')
        ..addFont(rootBundle.load('packages/stint_hologram/assets/B612.ttf')))
      .load(),
]);

/// Opens the study with both there in its first frame.
Future<Widget> openStintHologram(StintLaunch launch) async {
  await loadHologramSite();
  return StintHologram(launch: launch);
}

/// Stint in Hologram. A host app can load this library deferred and mount
/// this widget.
class StintHologram extends StatefulWidget {
  const StintHologram({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintHologram> createState() => _AppState();
}

class _AppState extends State<StintHologram> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final workspace = GlobalKey<_WorkspaceState>();

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model.settings,
    builder: (context, _) {
      final prefs = model.settings;
      final home = _Workspace(key: workspace, model: model);
      HologramThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        return prefs.compact
            ? theme.copyWith(density: HologramDensity.compact)
            : theme;
      }

      return HologramApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.light => Brightness.light,
          Appearance.dark => Brightness.dark,
        },
        debugShowCheckedModeBanner: false,
        title: 'Stint',
        locale: prefs.language.locale,
        supportedLocales: StintLanguage.locales,
        home: home,
        builder: (context, child) => StintTapTargets(
          settings: prefs,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: prefs.scale == null
                  ? MediaQuery.textScalerOf(context)
                  : TextScaler.linear(prefs.scale!),
            ),
            child: StudioKeys(
              host: workspace,
              onSearch: () => workspace.currentState?.openSearch(),
              child: StudioScope(
                crew: model.crew,
                host: workspace,
                child: child!,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Workspace extends StatefulWidget {
  const _Workspace({super.key, required this.model});
  final StintController model;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
