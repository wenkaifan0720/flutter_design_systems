import 'dart:math' as math;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';
import 'fonts.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads the typefaces before a host app mounts its study.
Future<Widget> openStintAntDesign(StintLaunch launch) async {
  await Future.wait([loadAntDesignSiteFonts(), siteStyleFonts.loadFor(launch)]);
  return StintAntDesign(launch: launch);
}

/// Stint in Ant Design. A host app can load this library deferred and mount this
/// widget.
class StintAntDesign extends StatefulWidget {
  const StintAntDesign({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintAntDesign> createState() => _AppState();
}

class _AppState extends State<StintAntDesign> {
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
      AntThemeData themed(Brightness brightness) => siteThemeOn(
        context,
        prefs.preset,
        prefs.accent,
        brightness,
        density: prefs.compact ? AntDensity.compact : AntDensity.standard,
      );
      return AntApp(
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
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        onGenerateInitialRoutes: (_) => [
          AntPageRoute<void>(builder: (_) => home()),
        ],
        onGenerateRoute: (_) => AntPageRoute<void>(builder: (_) => home()),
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
