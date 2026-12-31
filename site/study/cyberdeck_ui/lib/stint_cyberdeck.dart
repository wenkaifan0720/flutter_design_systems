import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show listEquals, mapEquals;
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show
        CyberdeckCheckIndicator,
        CyberdeckOnFill,
        CyberdeckPipSpec,
        CyberdeckPips,
        cyberdeckBorder,
        cyberdeckCut,
        cyberdeckFocusColorOn,
        cyberdeckLabelStyle;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/field.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/net.dart';
part 'src/projects.dart';
part 'src/time.dart';

const double _wideWidth = 1024, _pageWidth = 1200;

/// Loads Cyberpunk's typeface before a host app mounts its study.
Future<Widget> openStintCyberdeck(StintLaunch launch) async {
  await cyberdeckLoadFonts();
  return StintCyberdeck(launch: launch);
}

/// Stint in Cyberpunk. A host app can load this library deferred and mount this
/// widget.
class StintCyberdeck extends StatefulWidget {
  const StintCyberdeck({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintCyberdeck> createState() => _StintCyberdeckState();
}

class _StintCyberdeckState extends State<StintCyberdeck> {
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
      CyberdeckThemeData themed(Brightness brightness) =>
          siteThemeOn(context, prefs.preset, prefs.accent, brightness);
      return CyberdeckApp(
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
