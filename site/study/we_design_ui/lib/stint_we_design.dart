import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'design/theme.dart';
import 'fonts.dart';

part 'src/workspace.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/talk.dart';
part 'src/form.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads the typefaces before a host app mounts its study.
Future<Widget> openStintWeDesign(StintLaunch launch) async {
  await loadWeDesignSiteFonts();
  return StintWeDesign(launch: launch);
}

/// Stint in WeUI. A host app can load this library deferred and mount this
/// widget.
class StintWeDesign extends StatefulWidget {
  const StintWeDesign({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintWeDesign> createState() => _AppState();
}

class _AppState extends State<StintWeDesign> {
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
      WeThemeData themed(Brightness brightness) =>
          siteThemeOn(context, prefs.preset, prefs.accent, brightness);
      return WeApp(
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
          WePageRoute<void>(builder: (_) => home()),
        ],
        onGenerateRoute: (_) => WePageRoute<void>(builder: (_) => home()),
        builder: (context, child) => StintTapTargets(
          settings: prefs,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: _textScale(context, prefs),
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

/// The reader's text size, larger still in care mode.
TextScaler _textScale(BuildContext context, StintSettings prefs) {
  final own = prefs.scale == null
      ? MediaQuery.textScalerOf(context)
      : TextScaler.linear(prefs.scale!);
  return prefs.preset == 'care' ? TextScaler.linear(own.scale(1) * 1.2) : own;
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
