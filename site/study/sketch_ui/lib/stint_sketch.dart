import 'dart:math' as math;

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_parts.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/contents.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/talk.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Opens the standalone app and the documentation site's embed with the same
/// bundled faces.
Future<Widget> openStintSketch(StintLaunch launch) async {
  await sketchLoadFonts();
  return StintSketch(launch: launch);
}

/// Stint in Sketch: the studio's notebook. People write in pen, the agents in
/// pencil: what one of them suggests stands in dashes until somebody goes over
/// it. What a page is about stands in its margin.
class StintSketch extends StatefulWidget {
  const StintSketch({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintSketch> createState() => _StintSketchState();
}

class _StintSketchState extends State<StintSketch> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
    stylePalettes: _stylePalettes,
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
      final settings = model.settings;
      SketchThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          settings.preset,
          settings.accent,
          brightness,
        );
        return settings.compact
            ? theme.copyWith(density: RawDensity.compact)
            : theme;
      }

      return SketchApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (settings.appearance) {
          Appearance.system => null,
          Appearance.light => Brightness.light,
          Appearance.dark => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: settings.language.locale,
        supportedLocales: StintLanguage.locales,
        home: _Workspace(key: workspace, model: model),
        builder: (context, child) => StintTapTargets(
          settings: settings,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: settings.scale == null
                  ? MediaQuery.textScalerOf(context)
                  : TextScaler.linear(settings.scale!),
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

List<StintPalette> _offered(List<RawNamedPalette> palettes) => [
  for (final palette in palettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
final _palettes = _offered(sitePalettes);
final _stylePalettes = {
  for (final MapEntry(key: style, value: palettes) in siteStylePalettes.entries)
    style: _offered(palettes),
};
