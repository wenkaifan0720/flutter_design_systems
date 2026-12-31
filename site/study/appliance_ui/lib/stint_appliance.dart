import 'dart:math' as math;

import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/display.dart';
part 'src/paper.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads the bundled look typography before a host app mounts its study.
Future<Widget> openStintAppliance(StintLaunch launch) async {
  await applianceLoadFonts();
  return StintAppliance(launch: launch);
}

/// Stint in Appliance: a device on a desk. What runs is on its display, what one
/// decides is on its keys, and the day's plan is the slip of paper it prints. A
/// host app can load this library deferred and mount this widget.
class StintAppliance extends StatefulWidget {
  const StintAppliance({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintAppliance> createState() => _AppState();
}

class _AppState extends State<StintAppliance> {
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
      Widget home() => _Workspace(key: workspace, model: model);
      ApplianceThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        return _sized(
          prefs.compact ? theme.copyWith(density: RawDensity.compact) : theme,
        );
      }

      return ApplianceApp(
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
        onGenerateInitialRoutes: (_) => [_rootPage((_) => home())],
        onGenerateRoute: (_) => _rootPage((_) => home()),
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

// A shell and its destination root keep their element trees while a page or
// dialog moves above them. The pushed editor still takes Appliance's motion.
Route<void> _rootPage(WidgetBuilder builder) => PageRouteBuilder<void>(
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
