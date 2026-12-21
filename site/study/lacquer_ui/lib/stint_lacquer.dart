import 'dart:math' show max;
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:lacquer_ui/lacquer_parts.dart' show LacquerCheckIndicator;
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/detail.dart';
part 'src/time_settings.dart';
part 'src/report.dart';

/// Opens the standalone app and the documentation site's embed with the same
/// bundled faces.
Future<Widget> openStintLacquer(StintLaunch launch) async {
  await lacquerLoadFonts();
  return StintLacquer(launch: launch);
}

class StintLacquer extends StatefulWidget {
  const StintLacquer({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintLacquer> createState() => _StintLacquerState();
}

class _StintLacquerState extends State<StintLacquer> {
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
      final settings = model.settings;
      Widget page(BuildContext _) => _Workspace(key: workspace, model: model);
      LacquerThemeData themed(Brightness brightness) {
        final theme = siteTheme(settings.preset, settings.accent, brightness);
        if (settings.compact) {
          return theme.copyWith(density: RawDensity.compact);
        }
        return theme;
      }

      return LacquerApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (settings.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: settings.language.locale,
        supportedLocales: StintLanguage.locales,
        // A pushed page (a task on a phone) comes in as Lacquer turns its
        // pages.

        onGenerateInitialRoutes: (_) => [_root(page)],
        onGenerateRoute: (_) => _root(page),
        builder: (ctx, child) => StintTapTargets(
          settings: settings,
          child: MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: settings.scale == null
                  ? MediaQuery.textScalerOf(ctx)
                  : TextScaler.linear(settings.scale!),
            ),
            child: RawCommandShortcut(
              onOpen: () => workspace.currentState?.palette(),
              child: CallbackShortcuts(
                bindings: {
                  for (final meta in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: meta,
                      control: !meta,
                    ): () =>
                        workspace.currentState?.save(),
                },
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
  pageBuilder: (ctx, _, _) => builder(ctx),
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
