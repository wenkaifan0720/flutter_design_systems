import 'dart:math' as math;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/files.dart';
part 'src/find.dart';
part 'src/kit.dart';
part 'src/localizations.dart';
part 'src/parts.dart';
part 'src/projects.dart';
part 'src/shapes.dart';
part 'src/talk.dart';
part 'src/time.dart';
part 'src/today.dart';
part 'src/workspace.dart';

/// Loads the look's fonts before a host app mounts Stint.
Future<Widget> openStintMaterialExpressive(StintLaunch launch) async {
  await expressiveLoadFonts();
  return StintMaterialExpressive(launch: launch);
}

/// Stint in Material 3 Expressive. A host app can load this library deferred and
/// mount this widget.
class StintMaterialExpressive extends StatefulWidget {
  const StintMaterialExpressive({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintMaterialExpressive> createState() => _AppState();
}

class _AppState extends State<StintMaterialExpressive> {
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
      Route<void> route() => ExpressivePageRoute<void>(
        builder: (_) => _Workspace(key: workspace, model: model),
      );
      // Standard unless the reader picks Compact: left to the platform, a Mac or
      // a PC would be compact with the switch off.
      ExpressiveThemeData themed(Brightness brightness) =>
          siteThemeOn(context, prefs.preset, prefs.accent, brightness).copyWith(
            density: prefs.compact
                ? ExpressiveDensity.compact
                : ExpressiveDensity.standard,
          );

      return ExpressiveApp(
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
        localizationsDelegates: const [
          _StintControls(),
          ExpressiveLocalizations.delegate,
        ],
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
