import 'dart:math' as math;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/files.dart';
part 'src/find.dart';
part 'src/kit.dart';
part 'src/localizations.dart';
part 'src/parts.dart';
part 'src/projects.dart';
part 'src/talk.dart';
part 'src/time.dart';
part 'src/today.dart';
part 'src/workspace.dart';

/// Loads the look's fonts before a host app mounts Stint.
Future<Widget> openStintFluent2Design(StintLaunch launch) async {
  await loadStintFluent2Fonts();
  return StintFluent2Design(launch: launch);
}

/// The look's typeface has no Arabic: Stint brings one, for itself alone and
/// inside a host app.
Future<void> loadStintFluent2Fonts() async {
  const face = 'assets/fonts/NotoSansArabic-Regular.ttf';
  const embedded = 'packages/stint_fluent2_design/$face';
  final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
  final arabic = FontLoader(_arabic)
    ..addFont(
      rootBundle.load(assets.listAssets().contains(embedded) ? embedded : face),
    );
  await Future.wait([fluent2LoadFonts(), arabic.load()]);
}

const _arabic = 'packages/stint_fluent2_design/StintArabic';

/// Stint in Fluent 2. A host app can load this library deferred and mount this
/// widget.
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
      Route<void> route() => Fluent2PageRoute<void>(
        builder: (_) => _Workspace(key: workspace, model: model),
      );
      Fluent2ThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        return theme.copyWith(
          density: prefs.compact ? Fluent2Density.compact : null,
          typeRamp: MediaQuery.sizeOf(context).width < 600
              ? _onPhone(theme.typeRamp)
              : null,
          fontFamilyFallback: const [_arabic],
        );
      }

      return Fluent2App(
        light: themed(Brightness.light),
        dark: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.light => Brightness.light,
          Appearance.dark => Brightness.dark,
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

/// Fluent's steps as a phone reads them: its words are two larger than at a desk,
/// so that every part of the look, a field, a menu, a notice, has the pages' sizes.
Fluent2TypeRamp _onPhone(Fluent2TypeRamp desk) => desk.copyWith(
  caption2: desk.caption1,
  caption2Strong: desk.caption1Strong,
  caption1: desk.body1,
  caption1Strong: desk.body1Strong,
  caption1Stronger: desk.body1Stronger,
  body1: desk.body2,
  body1Strong: desk.subtitle2,
  body1Stronger: desk.subtitle2Stronger,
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
