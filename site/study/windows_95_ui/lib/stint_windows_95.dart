import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';
import 'package:windows_95_ui/windows_95_ui.dart';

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
Future<Widget> openStintWindows95(StintLaunch launch) async {
  await win95LoadFonts();
  return StintWindows95(launch: launch);
}

/// Stint in Windows 95: a program of the late nineties, in a window with its menus,
/// its tool bar and a tree of its places. A talk opens in a window over it, both are
/// on the task bar, and what waits is read as mail was: the list above, the chosen
/// one's words and answers below.
class StintWindows95 extends StatefulWidget {
  const StintWindows95({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintWindows95> createState() => _AppState();
}

class _AppState extends State<StintWindows95> {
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
      Win95ThemeData themed(Brightness brightness) =>
          siteThemeOn(context, prefs.preset, prefs.accent, brightness);
      final scaler = prefs.scale == null
          ? MediaQuery.textScalerOf(context)
          : TextScaler.linear(prefs.scale!);

      // The type has the reader's size from where the app starts, so the chosen size
      // is given above it.
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          // Stint writes its times on the 24-hour clock.
          alwaysUse24HourFormat: true,
          textScaler: scaler,
        ),
        child: Win95App(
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
