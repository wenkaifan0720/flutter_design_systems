import 'dart:math' as math;

import 'package:carbon_ui/carbon_parts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/header.dart';
part 'src/side.dart';
part 'src/page.dart';
part 'src/table.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/field.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Opens the app and the documentation site's embed with the same bundled faces.
Future<Widget> openStintCarbon(StintLaunch launch) async {
  await carbonLoadFonts();
  return StintCarbon(launch: launch);
}

/// Stint in IBM Carbon. A host app can load this library deferred and mount this
/// widget.
class StintCarbon extends StatefulWidget {
  const StintCarbon({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintCarbon> createState() => _AppState();
}

class _AppState extends State<StintCarbon> {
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
      CarbonThemeData themed(Brightness brightness) =>
          siteThemeOn(context, prefs.preset, prefs.accent, brightness);
      return CarbonApp(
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
            child: _OneHeight(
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

/// Carbon's buttons at the size of its fields, so that a line of both has one
/// height: 40 at a desk, 48 under a finger.
class _OneHeight extends StatelessWidget {
  const _OneHeight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = CarbonTheme.of(context);
    return CarbonTheme(
      data: look.copyWith(
        metrics: look.metrics.copyWith(buttonHeight: look.fieldHeight),
      ),
      child: child,
    );
  }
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
