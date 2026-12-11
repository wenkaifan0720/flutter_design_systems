import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:pixel_art_ui_ja/pixel_art_ui_ja.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_pixel_art/design/theme.dart';
import 'package:ui_core/ui_core.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/detail.dart';
part 'src/time_settings.dart';

/// Opens the standalone app and the documentation site's embed with Pixel's
/// bundled faces.
Future<Widget> openStintPixelArt(StintLaunch launch) async {
  await pixelLoadFonts();
  if (launch.language == StintLanguage.ja) await _loadJapanese();
  return StintPixelArt(launch: launch);
}

// Japanese draws in Pixel's Japanese faces (pixel_art_ui_ja), fetched the
// first time the planner shows Japanese: in its other languages they never
// load. Text set before they arrive is laid out again when they do.
Future<void>? _japanese;
Future<void> _loadJapanese() => _japanese ??= pixelLoadJaFonts();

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
      if (settings.language == StintLanguage.ja) unawaited(_loadJapanese());
      // Pixel spends the reader's text size on its own ladder of whole font
      // pixels, read where the app's theme starts: the chosen size is given
      // above the app.
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: settings.scale == null
              ? MediaQuery.textScalerOf(context)
              : TextScaler.linear(settings.scale!),
        ),
        child: PixelApp(
          theme: siteTheme(settings.preset, settings.accent, Brightness.light),
          darkTheme: siteTheme(
            settings.preset,
            settings.accent,
            Brightness.dark,
          ),
          brightness: switch (settings.appearance) {
            Appearance.system => null,
            Appearance.day => Brightness.light,
            Appearance.night => Brightness.dark,
          },
          title: 'Stint',
          debugShowCheckedModeBanner: false,
          locale: settings.language.locale,
          supportedLocales: StintLanguage.locales,
          home: _Workspace(key: workspace, model: model),
          builder: (context, child) => StintTapTargets(
            settings: settings,
            child: RawCommandShortcut(
              onOpen: () => workspace.currentState?.palette(),
              child: CallbackShortcuts(
                bindings: {
                  for (final meta in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: meta,
                      control: !meta,
                    ): () =>
                        workspace.currentState?.save(),
                },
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
