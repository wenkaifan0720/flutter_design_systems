import 'dart:math' as math;

import 'package:brutal_ui/brutal_parts.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/kit.dart';
part 'src/sheet.dart';
part 'src/pieces.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads Brutalism's typeface before a host app mounts its study.
Future<Widget> openStintBrutal(StintLaunch launch) async {
  await brutalLoadFonts();
  return StintBrutal(launch: launch);
}

/// Stint in Brutalism. A host app can load this library deferred and mount
/// this widget.
class StintBrutal extends StatefulWidget {
  const StintBrutal({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintBrutal> createState() => _AppState();
}

class _AppState extends State<StintBrutal> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
    stylePalettes: _stylePalettes,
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
      BrutalThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        return prefs.compact
            ? theme.copyWith(density: BrutalDensity.compact)
            : theme;
      }

      return BrutalApp(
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

List<StintPalette> _offered(List<RawNamedPalette> palettes) => [
  for (final palette in palettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
final _palettes = _offered(sitePalettes);
final _stylePalettes = {
  for (final MapEntry(key: style, value: palettes) in siteStylePalettes.entries)
    style: _offered(palettes),
};
