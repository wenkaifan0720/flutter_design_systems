import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/desk.dart';
part 'src/bar.dart';
part 'src/side.dart';
part 'src/kit.dart';
part 'src/window.dart';
part 'src/talk.dart';
part 'src/marks.dart';
part 'src/signs.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Opens the standalone app and the documentation site's embed with the same
/// typefaces.
Future<Widget> openStintMacOs9(StintLaunch launch) async {
  await macOs9LoadFonts();
  return StintMacOs9(launch: launch);
}

/// Stint in Mac OS 9: a program of the late nineties. One menu bar stands over
/// windows that overlap, lists have columns, and what waits is read as mail was:
/// the list above, the chosen one's words and answers below.
class StintMacOs9 extends StatefulWidget {
  const StintMacOs9({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintMacOs9> createState() => _AppState();
}

class _AppState extends State<StintMacOs9> {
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
      MacOs9ThemeData themed(Brightness brightness) =>
          siteThemeOn(context, prefs.preset, prefs.accent, brightness);
      final scaler = prefs.scale == null
          ? MediaQuery.textScalerOf(context)
          : TextScaler.linear(prefs.scale!);

      // Mac OS 9 sets its type in the reader's size where its theme starts, so the
      // chosen size is given above the app.
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          // Stint writes its times on the 24-hour clock.
          alwaysUse24HourFormat: true,
          textScaler: scaler,
        ),
        child: MacOs9App(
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
          home: _Workspace(key: workspace, model: model),
          builder: (context, child) => StintTapTargets(
            settings: prefs,
            child: StintTextSize(
              size: scaler.scale(1) * themed(Brightness.light).pixelSize,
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

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
