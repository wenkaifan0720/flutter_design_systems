import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/glyphs.dart';
part 'src/marks.dart';
part 'src/field.dart';
part 'src/files.dart';
part 'src/widgets.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads Nothing's typefaces before a host app mounts its study.
Future<Widget> openStintNothing(StintLaunch launch) async {
  await nothingLoadFonts();
  return StintNothing(launch: launch);
}

/// Stint in Nothing. A host app can load this library deferred and mount this
/// widget.
class StintNothing extends StatefulWidget {
  const StintNothing({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintNothing> createState() => _StintNothingState();
}

class _StintNothingState extends State<StintNothing> {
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
      NothingThemeData themed(Brightness brightness) =>
          _sized(siteThemeOn(context, prefs.preset, prefs.accent, brightness));
      return NothingApp(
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

/// How high a button, a choice and the search are, on every page and at every
/// width: as the system's own round keys.
const _height = 40.0;

/// [look] with all of them that high, and one size for the words on them.
NothingThemeData _sized(NothingThemeData look) {
  const line = WidgetStatePropertyAll(Size(0, _height));
  final key = NothingStyle(
    minimumSize: line,
    textStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: look.textTheme.label.fontSize),
    ),
  );
  return look.copyWith(
    buttonStyle: key.merge(look.buttonStyle),
    iconButtonStyle: const NothingStyle(
      minimumSize: WidgetStatePropertyAll(Size.square(_height)),
    ).merge(look.iconButtonStyle),
    segmentedStyle: const NothingStyle(minimumSize: line)
        .merge(look.segmentedStyle),
    toggleGroupStyle: const NothingStyle(minimumSize: line)
        .merge(look.toggleGroupStyle),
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
