import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:terminal_ui/terminal_parts.dart'
    show
        TermCursorSpan,
        termHoverTextColor,
        termKeyLabel,
        termKeysShown,
        termStrokeWidth;
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/log.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Opens Stint with Terminal's bundled monospace faces.
Future<Widget> openStintTerminal(StintLaunch launch) async {
  await termLoadFonts();
  return StintTerminal(launch: launch);
}

/// Stint in Terminal: one screen of panes, worked by keys.
class StintTerminal extends StatefulWidget {
  const StintTerminal({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintTerminal> createState() => _AppState();
}

class _AppState extends State<StintTerminal> {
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
      final prefs = model.settings;
      TermThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        if (prefs.compact) {
          return theme.copyWith(
            grid: theme.grid.copyWith(
              lineHeight: (theme.grid.fontSize * 4 / 3).roundToDouble(),
            ),
          );
        }
        return theme;
      }

      return TermApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.light => Brightness.light,
          Appearance.dark => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: prefs.language.locale,
        supportedLocales: StintLanguage.locales,
        home: _Workspace(key: workspace, model: model),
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
            child: RawCommandShortcut(
              onOpen: () => workspace.currentState?.openSearch(),
              child: CallbackShortcuts(
                bindings: {
                  for (final meta in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: meta,
                      control: !meta,
                    ): () =>
                        workspace.currentState?.save(),
                  for (final MapEntry(key: place, value: key)
                      in _placeKeys.entries)
                    key: () => workspace.currentState?.goByKey(place),
                  _timerKey: () => workspace.currentState?.timerKey(),
                  _switchKey: () => workspace.currentState?.switchKey(),
                },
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

/// The keys of the places, from anywhere.
const _placeKeys = {
  Place.today: SingleActivator(LogicalKeyboardKey.digit1, alt: true),
  Place.tasks: SingleActivator(LogicalKeyboardKey.digit2, alt: true),
  Place.time: SingleActivator(LogicalKeyboardKey.digit3, alt: true),
  Place.projects: SingleActivator(LogicalKeyboardKey.digit4, alt: true),
  Place.chats: SingleActivator(LogicalKeyboardKey.digit5, alt: true),
  Place.settings: SingleActivator(LogicalKeyboardKey.digit6, alt: true),
};

/// The timer's: one stops it or starts it, the other turns it to another task.
const _timerKey = SingleActivator(LogicalKeyboardKey.keyT, alt: true);
const _switchKey = SingleActivator(LogicalKeyboardKey.keyW, alt: true);

List<StintPalette> _offered(List<RawNamedPalette> palettes) => [
  for (final palette in palettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
final _palettes = _offered(sitePalettes);
final _stylePalettes = {
  for (final MapEntry(key: style, value: palettes) in siteStylePalettes.entries)
    style: _offered(palettes),
};
