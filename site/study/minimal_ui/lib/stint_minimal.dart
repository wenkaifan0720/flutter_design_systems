import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;
import 'package:minimal_ui/minimal_host.dart' show MinimalChromeMetrics;
import 'package:minimal_ui/minimal_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/week_summary.dart';
part 'src/localizations.dart';
part 'src/tasks.dart';
part 'src/detail.dart';
part 'src/time_settings.dart';

/// Loads the bundled look typography before a host app mounts its study.
Future<Widget> openStintMinimal(StintLaunch launch) async {
  await minimalLoadFonts();
  return StintMinimal(launch: launch);
}

/// Stint in Minimal. A host app can load this library deferred and mount this widget.
class StintMinimal extends StatefulWidget {
  const StintMinimal({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintMinimal> createState() => _AppState();
}

class _AppState extends State<StintMinimal> {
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
      Widget home() => _Workspace(key: workspace, model: model);
      MinimalThemeData themed(Brightness brightness) {
        final theme = siteTheme(prefs.preset, prefs.accent, brightness);
        if (prefs.compact) {
          return theme.copyWith(density: MinimalDensity.compact);
        }
        return theme;
      }

      return MinimalApp(
        light: themed(Brightness.light),
        dark: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        debugShowCheckedModeBanner: false,
        title: 'Stint',
        locale: prefs.language.locale,
        supportedLocales: StintLanguage.locales,
        localizationsDelegates: [
          ..._stintControls,
          MinimalLocalizations.delegate,
        ],

        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(builder: (_) => home()),
        ],
        onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => home()),
        builder: (ctx, child) => StintTapTargets(
          settings: prefs,
          child: MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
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
                      workspace.currentState?.palette(),
                  SingleActivator(
                    LogicalKeyboardKey.keyS,
                    meta: meta,
                    control: !meta,
                  ): () =>
                      workspace.currentState?.saveShortcut(),
                },
              },
              child: child!,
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
