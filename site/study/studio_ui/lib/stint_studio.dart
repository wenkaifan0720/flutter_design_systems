import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:studio_ui/studio_parts.dart' hide StudioCommand, StudioHost;
import 'package:studio_ui/studio_ui.dart' as rack show StudioCommand;

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/transport.dart';
part 'src/side.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

final _stationFonts = Future.wait([
  studioLoadFonts(),
  (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
        rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
      ))
      .load(),
]);

/// Opens the standalone app and the documentation site's embed with the same
/// text and icon faces.
Future<Widget> openStintStudio(StintLaunch launch) async {
  await _stationFonts;
  return StintStudio(launch: launch);
}

/// Stint in Studio: a recording session. The running task is on the transport,
/// every task is a track, and everybody at work has a meter that moves.
class StintStudio extends StatefulWidget {
  /// Opens the workspace with the given launch options and optional repository.
  const StintStudio({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  /// The initial place, preferences and fixture scenario.
  final StintLaunch launch;

  /// An optional repository to inspect or retain the team’s edits.
  final StintRepository? repository;

  @override
  State<StintStudio> createState() => _StintStudioState();
}

class _StintStudioState extends State<StintStudio> {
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
      StudioThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          settings.preset,
          settings.accent,
          brightness,
        );
        return _sized(
          settings.compact
              ? theme.copyWith(density: RawDensity.compact)
              : theme,
        );
      }

      return StudioApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (settings.appearance) {
          Appearance.system => null,
          Appearance.light => Brightness.light,
          Appearance.dark => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: settings.language.locale,
        supportedLocales: StintLanguage.locales,
        home: _Workspace(key: workspace, model: model),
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
