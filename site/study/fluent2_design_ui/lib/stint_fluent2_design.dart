import 'dart:math' show max;
import 'dart:math' as math;

import 'package:fluent2_design_ui/fluent2_design_parts.dart'
    show Fluent2MenuRowSurface, fluent2Initials;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/detail.dart';
part 'src/localizations.dart';
part 'src/time_settings.dart';
part 'src/report.dart';

Future<Widget> openStintFluent2Design(StintLaunch launch) async {
  await loadStintFluent2Fonts();
  return StintFluent2Design(launch: launch);
}

/// Fluent2 Text covers the Latin script. Load the Arabic face for both the
/// standalone study and the documentation site's embed.
Future<void> loadStintFluent2Fonts() async {
  const face = 'assets/fonts/NotoSansArabic-Regular.ttf';
  const embedded = 'packages/stint_fluent2_design/$face';
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  final arabic = FontLoader('packages/stint_fluent2_design/StintArabic')
    ..addFont(
      rootBundle.load(assets.listAssets().contains(embedded) ? embedded : face),
    );
  await Future.wait([fluent2LoadFonts(), arabic.load()]);
}

class StintFluent2Design extends StatefulWidget {
  const StintFluent2Design({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintFluent2Design> createState() => _AppState();
}

class _AppState extends State<StintFluent2Design> {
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
      Route<void> route() => Fluent2PageRoute<void>(
        builder: (_) => _Workspace(key: workspace, model: model),
      );
      Fluent2ThemeData themed(Brightness brightness) {
        final theme = siteTheme(prefs.preset, prefs.accent, brightness);
        if (prefs.compact) {
          return theme.copyWith(density: Fluent2Density.compact);
        }
        return theme;
      }

      return Fluent2App(
        light: themed(Brightness.light),
        dark: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        debugShowCheckedModeBanner: false,
        title: 'Stint',
        locale: prefs.language.locale,
        supportedLocales: StintLanguage.locales,
        localizationsDelegates: const [
          _StintControls(),
          Fluent2Localizations.delegate,
        ],

        onGenerateInitialRoutes: (_) => [route()],
        onGenerateRoute: (_) => route(),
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
                      workspace.currentState?.save(),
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
