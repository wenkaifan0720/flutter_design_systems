import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/cab.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/field.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads Streamline's typeface before a host app mounts its study.
Future<Widget> openStintStreamline(StintLaunch launch) async {
  await streamlineLoadFonts();
  return StintStreamline(launch: launch);
}

/// Stint in Streamline. A host app can load this library deferred and mount this
/// widget.
class StintStreamline extends StatefulWidget {
  const StintStreamline({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintStreamline> createState() => _StintStreamlineState();
}

class _StintStreamlineState extends State<StintStreamline> {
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
      StreamlineThemeData themed(Brightness brightness) =>
          _sized(siteThemeOn(context, prefs.preset, prefs.accent, brightness));
      return StreamlineApp(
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

/// [look] with buttons and banks of keys as high as its search field, on every
/// page: 46, and 38 on a computer, a button's bezel being 2 of them.
StreamlineThemeData _sized(StreamlineThemeData look) {
  StreamlineStyle high(double height, StreamlineStyle? style) =>
      StreamlineStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(0, look.density.height(height)),
        ),
      ).merge(style);
  return look.copyWith(
    buttonStyle: high(44, look.buttonStyle),
    primaryButtonStyle: high(44, look.primaryButtonStyle),
    textButtonStyle: high(44, look.textButtonStyle),
    segmentedStyle: high(46, look.segmentedStyle),
    toggleGroupStyle: high(46, look.toggleGroupStyle),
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
