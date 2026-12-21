import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_polariscope/design/theme.dart';
import 'package:ui_core/ui_core.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/detail.dart';
part 'src/time_settings.dart';
part 'src/report.dart';

/// Opens the standalone app and the documentation site's embed with
/// Polariscope's bundled faces.
Future<Widget> openStintPolariscope(StintLaunch launch) async {
  await polariscopeLoadFonts();
  return StintPolariscope(launch: launch);
}

class StintPolariscope extends StatefulWidget {
  const StintPolariscope({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintPolariscope> createState() => _StintPolariscopeState();
}

class _StintPolariscopeState extends State<StintPolariscope> {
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
      // The chosen text size is given above the app, where its theme reads
      // the reader's.
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          // Stint writes its times on the 24-hour clock.
          alwaysUse24HourFormat: true,
          textScaler: settings.scale == null
              ? MediaQuery.textScalerOf(context)
              : TextScaler.linear(settings.scale!),
        ),
        child: PolariscopeApp(
          theme: siteTheme(settings.preset, settings.accent, Brightness.light),
          darkTheme: siteTheme(
            settings.preset,
            settings.accent,
            Brightness.dark,
          ),
          brightness: switch (settings.appearance) {
            Appearance.system => null,
            Appearance.day => Brightness.light,
            Appearance.night => Brightness.dark,
          },
          title: 'Stint',
          debugShowCheckedModeBanner: false,
          locale: settings.language.locale,
          supportedLocales: StintLanguage.locales,
          home: _Workspace(key: workspace, model: model),
          builder: (context, child) => StintTapTargets(
            settings: settings,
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
