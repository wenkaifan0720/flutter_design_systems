import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

part 'src/files.dart';
part 'src/find.dart';
part 'src/kit.dart';
part 'src/parts.dart';
part 'src/projects.dart';
part 'src/sheets.dart';
part 'src/talk.dart';
part 'src/time.dart';
part 'src/today.dart';
part 'src/workspace.dart';

Future<Widget> openStintCupertino(StintLaunch launch) async =>
    StintCupertino(launch: launch);

/// Stint on Flutter's own Cupertino library. A host app can load this library
/// deferred and mount this widget.
class StintCupertino extends StatefulWidget {
  const StintCupertino({
    this.launch = const StintLaunch(),
    this.repository,
    super.key,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintCupertino> createState() => _AppState();
}

class _AppState extends State<StintCupertino> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: stintCupertinoPalettes,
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
      final s = model.settings;
      return CupertinoApp(
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          ...GlobalCupertinoLocalizations.delegates,
          ...RawWidgetsLocalizations.delegates,
        ],
        supportedLocales: StintLanguage.locales,
        locale: s.language.locale,
        theme: stintCupertinoTheme(s.accent, switch (s.appearance) {
          Appearance.dark => Brightness.dark,
          Appearance.light => Brightness.light,
          Appearance.system => null,
        }),
        builder: (context, child) => StintTapTargets(
          settings: s,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: s.scale == null
                  ? MediaQuery.textScalerOf(context)
                  : TextScaler.linear(s.scale!),
            ),
            child: StudioKeys(
              host: workspace,
              onSearch: () => workspace.currentState?.openSearch(),
              child: StudioScope(
                crew: model.crew,
                host: workspace,
                // What Tab goes to comes into view whichever way it lies;
                // Flutter's own way scrolls with the key alone.
                child: FocusTraversalGroup(
                  policy: ReadingOrderTraversalPolicy(
                    requestFocusCallback: rawFocusInView,
                  ),
                  child: _Notices(child: child!),
                ),
              ),
            ),
          ),
        ),
        home: _Workspace(key: workspace, model: model),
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

/// Cupertino's own system blue, then Stint's five seeds, for a host's
/// palette menu.
final stintCupertinoPalettes = StintAccent.palettesAfter(
  const StintPalette('look', CupertinoColors.systemBlue, label: 'Look’s own'),
);

/// The page under every screen.
const stintCupertinoGround = CupertinoColors.systemGroupedBackground;

/// The theme for palette [accent], one of [stintCupertinoPalettes], in
/// [brightness] (the platform's when null).
CupertinoThemeData stintCupertinoTheme(
  String? accent,
  Brightness? brightness,
) => CupertinoThemeData(brightness: brightness, primaryColor: _accent(accent));

/// The colours a host's palette menu draws for palette [accent]: the
/// theme's primary and the page under it.
List<Color> stintCupertinoSwatches(String accent, Brightness brightness) {
  Color resolve(Color color) => color is CupertinoDynamicColor
      ? (brightness == Brightness.dark ? color.darkColor : color.color)
      : color;
  return [
    resolve(stintCupertinoTheme(accent, brightness).primaryColor),
    resolve(stintCupertinoGround),
  ];
}

/// The palette's accent; in dark mode a lighter tone of its hue wherever the
/// colour itself would sink into the dark grounds (navy on black), as each
/// of iOS's system colours carries its own dark variant. The look's own
/// blue (null here) is the system's, dark variant and all.
Color? _accent(String? id) {
  final color = StintAccent.values.asNameMap()[id]?.color;
  if (color == null) return null;
  // The night's grouped rows, the lighter of the grounds the accent marks
  // (the page under them is black): words in the accent read there (4.5:1).
  final ground = CupertinoColors.secondarySystemGroupedBackground.darkColor;
  double ratio(Color c) =>
      (c.computeLuminance() + .05) / (ground.computeLuminance() + .05);
  var night = HSLColor.fromColor(color);
  while (ratio(night.toColor()) < 4.5 && night.lightness < 1) {
    night = night.withLightness(math.min(1, night.lightness + .01));
  }
  return CupertinoDynamicColor.withBrightness(
    color: color,
    darkColor: night.toColor(),
  );
}
