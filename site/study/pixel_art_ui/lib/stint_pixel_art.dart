import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:stint_pixel_art/design/theme.dart';
import 'package:ui_core/ui_core.dart';

part 'src/workspace.dart';
part 'src/menu.dart';
part 'src/status.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/crew.dart';
part 'src/marks.dart';
part 'src/talk.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Opens the standalone app and the documentation site's embed with Pixel's
/// bundled faces.
Future<Widget> openStintPixelArt(StintLaunch launch) async {
  await pixelLoadFonts();
  return StintPixelArt(launch: launch);
}

/// Stint in Pixel: a game one plays with the studio. The day's plan is the quest
/// log, the timer stands in the status bar of Today and Time, and the agents are
/// companions with faces of their own, who ask in a dialogue box.
class StintPixelArt extends StatefulWidget {
  const StintPixelArt({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintPixelArt> createState() => _StintPixelArtState();
}

class _StintPixelArtState extends State<StintPixelArt> {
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
      PixelThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          settings.preset,
          settings.accent,
          brightness,
        );
        return settings.compact
            ? theme.copyWith(density: PixelDensity.compact)
            : theme;
      }

      // Pixel spends the reader's text size on its own ladder of whole font
      // pixels, read where the app's theme starts: the chosen size is given
      // above the app.
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          // Stint writes its times on the 24-hour clock.
          alwaysUse24HourFormat: true,
          textScaler: settings.scale == null
              ? MediaQuery.textScalerOf(context)
              : TextScaler.linear(settings.scale!),
        ),
        child: PixelApp(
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
            // Its type is set at the reader's size already, and is as much larger as
            // its pixels are.
            child: StintTextSize(
              size:
                  PixelTheme.textScaleOf(context) *
                  themed(Brightness.light).pixelSize /
                  PixelGrid.defaultArtPixel,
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
