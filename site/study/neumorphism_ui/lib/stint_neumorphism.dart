import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/kit.dart';
part 'src/pieces.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads Neumorphism's typeface before a host app mounts its study.
Future<Widget> openStintNeumorphism(StintLaunch launch) async {
  await neumorphicLoadFonts();
  return StintNeumorphism(launch: launch);
}

/// Stint in Neumorphism. A host app can load this library deferred and mount
/// this widget.
class StintNeumorphism extends StatefulWidget {
  const StintNeumorphism({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintNeumorphism> createState() => _AppState();
}

class _AppState extends State<StintNeumorphism> {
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
      Widget home(BuildContext _) => _Workspace(key: workspace, model: model);
      NeumorphicThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        // For a finger all that is pressed is 44 high, for a pointer 40.
        return switch (theme.density) {
          _ when prefs.compact => theme.copyWith(
            density: NeumorphicDensity.compact,
          ),
          NeumorphicDensity.standard => theme.copyWith(
            density: NeumorphicDensity.comfortable,
          ),
          _ => theme,
        };
      }

      return NeumorphicApp(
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
        onGenerateInitialRoutes: (_) => [_root(home)],
        onGenerateRoute: (_) => _root(home),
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

Route<void> _root(WidgetBuilder builder) => PageRouteBuilder<void>(
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
  pageBuilder: (context, _, _) => builder(context),
);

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
