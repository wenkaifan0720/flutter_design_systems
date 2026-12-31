import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart'
    show RetroDesktopEqualRow, RetroDesktopOnHighlight, RetroDesktopPressable;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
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
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Opens the standalone app and the documentation site's embed with the same
/// text and icon faces.
Future<Widget> openStintRetroDesktop(StintLaunch launch) async {
  await retroDesktopLoadFonts();
  return StintRetroDesktop(launch: launch);
}

/// Stint in Retro Desktop: the studio's own computer. Every place is a window on
/// its desk, a talk a messenger's window beside your work, and the agents run in
/// the menu bar.
class StintRetroDesktop extends StatefulWidget {
  const StintRetroDesktop({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintRetroDesktop> createState() => _AppState();
}

class _AppState extends State<StintRetroDesktop> {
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
      Route<void> route() => RetroDesktopPageRoute<void>(
        builder: (_) => _Workspace(key: workspace, model: model),
      );
      RetroDesktopThemeData themed(Brightness brightness) {
        final look = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        // A field is as wide as its window.
        final theme = look.copyWith(
          textFieldTheme: RawStyle.layered([
            const RetroDesktopStyle(
              maximumSize: WidgetStatePropertyAll(Size.infinite),
            ),
            look.textFieldTheme,
          ]),
        );
        return prefs.compact
            ? theme.copyWith(density: RetroDesktopDensity.compact)
            : theme;
      }

      return RetroDesktopApp(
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
        onGenerateInitialRoutes: (_) => [route()],
        onGenerateRoute: (_) => route(),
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
            child: CallbackShortcuts(
              bindings: {
                for (final meta in [false, true]) ...{
                  SingleActivator(
                    LogicalKeyboardKey.keyK,
                    meta: meta,
                    control: !meta,
                  ): () =>
                      workspace.currentState?.openSearch(),
                  SingleActivator(
                    LogicalKeyboardKey.keyS,
                    meta: meta,
                    control: !meta,
                  ): () =>
                      workspace.currentState?.save(),
                },
              },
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
