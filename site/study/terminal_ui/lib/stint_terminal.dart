import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show SynchronousFuture, defaultTargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:terminal_ui/terminal_parts.dart'
    show termKeyLabel, termKeysShown, termMinTapTargetSize, termStrokeWidth;
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/localizations.dart';
part 'src/console.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/queue.dart';
part 'src/editor.dart';
part 'src/clock.dart';
part 'src/report.dart';

/// Opens the studio console with Terminal's bundled monospace faces.
Future<Widget> openStintTerminal(StintLaunch launch) async {
  await termLoadFonts();
  return StintTerminal(launch: launch);
}

class StintTerminal extends StatefulWidget {
  const StintTerminal({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintTerminal> createState() => _StintTerminalState();
}

class _StintTerminalState extends State<StintTerminal> {
  late final state = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final console = GlobalKey<_ConsoleState>();
  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state.settings,
    builder: (ctx, _) {
      final prefs = state.settings;
      TermThemeData themed(Brightness brightness) {
        final theme = siteTheme(prefs.preset, prefs.accent, brightness);
        if (prefs.compact) {
          return theme.copyWith(grid: const TermGrid(lineHeight: 20));
        }
        return theme;
      }

      return TermApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: prefs.language.locale,
        supportedLocales: StintLanguage.locales,
        localizationsDelegates: const [_JapaneseControls()],
        home: _Console(key: console, state: state),
        builder: (ctx, child) => StintTapTargets(
          settings: prefs,
          child: MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: prefs.scale == null
                  ? MediaQuery.textScalerOf(ctx)
                  : TextScaler.linear(prefs.scale!),
            ),
            child: RawCommandShortcut(
              onOpen: () => console.currentState?.commands(),
              child: CallbackShortcuts(
                bindings: {
                  for (final meta in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: meta,
                      control: !meta,
                    ): () =>
                        console.currentState?.save(),
                  for (final place in Place.values)
                    _windowKeys[place.index]: () =>
                        console.currentState?.go(place),
                  _timerKey: () => console.currentState?.timerKey(),
                  _switchKey: () => console.currentState?.switchKey(),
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

const _windowKeys = [
  SingleActivator(LogicalKeyboardKey.digit1, alt: true),
  SingleActivator(LogicalKeyboardKey.digit2, alt: true),
  SingleActivator(LogicalKeyboardKey.digit3, alt: true),
  SingleActivator(LogicalKeyboardKey.digit4, alt: true),
  SingleActivator(LogicalKeyboardKey.digit5, alt: true),
];

/// A short form: a sheet at a phone's foot; from 600 px a dialog where it
/// stays, as Sign out is, not a phone sheet hanging over the status line.
Future<T?> _raise<T>({
  required BuildContext context,
  required String semanticLabel,
  required WidgetBuilder builder,
}) => MediaQuery.sizeOf(context).width < 600
    ? showTermSheet<T>(
        context: context,
        semanticLabel: semanticLabel,
        builder: builder,
      )
    : showTermDialog<T>(
        context: context,
        semanticLabel: semanticLabel,
        builder: builder,
      );

/// [_raise]'s face: a [TermSheet] on a phone, a [TermDialog] from 600 px.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.footer,
    required this.actions,
    required this.child,
  });
  final String title, footer;
  final List<Widget> actions;
  final Widget child;
  @override
  Widget build(BuildContext context) => MediaQuery.sizeOf(context).width < 600
      ? TermSheet(
          title: Text(title),
          footer: Text(footer),
          actions: actions,
          child: child,
        )
      : TermDialog(
          title: Text(title),
          footer: Text(footer),
          actions: actions,
          content: child,
        );
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
