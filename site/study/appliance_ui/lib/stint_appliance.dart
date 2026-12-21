import 'dart:math' as math;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/week_summary.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/detail.dart';
part 'src/time_settings.dart';
part 'src/report.dart';

/// Loads the bundled look typography before a host app mounts its study.
Future<Widget> openStintAppliance(StintLaunch launch) async {
  await applianceLoadFonts();
  return StintAppliance(launch: launch);
}

/// Stint in Appliance. A host app can load this library deferred and mount this widget.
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
        final theme = siteTheme(prefs.preset, prefs.accent, brightness);
        if (prefs.compact) return theme.copyWith(density: RawDensity.compact);
        return theme;
      }

      return ApplianceApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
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
                      workspace.currentState?.palette(),
                  SingleActivator(
                    LogicalKeyboardKey.keyS,
                    meta: meta,
                    control: !meta,
                  ): () =>
                      workspace.currentState?.saveShortcut(),
                },
              },
              child: child!,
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

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
