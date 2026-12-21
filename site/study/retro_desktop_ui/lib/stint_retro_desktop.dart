import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart' show OverflowBoxFit, RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart'
    show
        RetroDesktopColumn,
        RetroDesktopEqualRow,
        RetroDesktopFlush,
        RetroDesktopGrow;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/localizations.dart';
part 'src/detail.dart';
part 'src/time_settings.dart';
part 'src/report.dart';

/// Opens the standalone app and the documentation site's embed with the same
/// text and icon faces.
Future<Widget> openStintRetroDesktop(StintLaunch launch) async {
  await retroDesktopLoadFonts();
  return StintRetroDesktop(launch: launch);
}

/// A team planner arranged as windows on a Retro Desktop workspace.
class StintRetroDesktop extends StatefulWidget {
  /// Opens the workspace with the given launch options and optional repository.
  const StintRetroDesktop({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  /// The initial place, preferences and fixture scenario.
  final StintLaunch launch;

  /// An optional repository to inspect or retain the team’s edits.
  final StintRepository? repository;

  @override
  State<StintRetroDesktop> createState() => _StintRetroDesktopState();
}

class _StintRetroDesktopState extends State<StintRetroDesktop> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  bool comfortable = false;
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
      Widget page(BuildContext _) => _Workspace(
        key: workspace,
        model: model,
        chooseDensity: (value) {
          settings.update(() {
            comfortable = value == RetroDesktopDensity.comfortable;
            settings.compact = value == RetroDesktopDensity.compact;
          });
        },
      );
      RetroDesktopThemeData themed(Brightness brightness) {
        final theme = siteTheme(settings.preset, settings.accent, brightness);
        if (settings.compact) {
          return theme.copyWith(density: RetroDesktopDensity.compact);
        }
        if (comfortable) {
          return theme.copyWith(density: RetroDesktopDensity.comfortable);
        }
        return theme;
      }

      return RetroDesktopApp(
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
        localizationsDelegates: const [_DesktopWordsDelegate()],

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
  const _Workspace({
    super.key,
    required this.model,
    required this.chooseDensity,
  });
  final StintController model;
  final ValueChanged<RetroDesktopDensity> chooseDensity;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
