import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

part 'src/files.dart';
part 'src/find.dart';
part 'src/kit.dart';
part 'src/parts.dart';
part 'src/projects.dart';
part 'src/time.dart';
part 'src/today.dart';
part 'src/workspace.dart';

Future<Widget> openStintMaterial(StintLaunch launch) async =>
    StintMaterial(launch: launch);

/// Stint on Flutter's own Material library. A host app can load this library
/// deferred and mount this widget.
class StintMaterial extends StatefulWidget {
  const StintMaterial({
    this.launch = const StintLaunch(),
    this.repository,
    super.key,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintMaterial> createState() => _AppState();
}

class _AppState extends State<StintMaterial> {
  late final model = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: stintMaterialPalettes,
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
      final s = model.settings;
      ThemeData theme(Brightness brightness) => stintMaterialTheme(
        s.accent,
        brightness,
        compact: s.compact,
        platform: RawPlatformScope.of(context),
      );
      return MaterialApp(
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ...RawWidgetsLocalizations.delegates,
        ],
        supportedLocales: StintLanguage.locales,
        locale: s.language.locale,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        themeMode: switch (s.appearance) {
          Appearance.system => ThemeMode.system,
          Appearance.dark => ThemeMode.dark,
          Appearance.light => ThemeMode.light,
        },
        builder: (context, child) => StintTapTargets(
          settings: s,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: s.scale == null
                  ? MediaQuery.textScalerOf(context)
                  : TextScaler.linear(s.scale!),
            ),
            child: StudioKeys(
              host: workspace,
              onSearch: () => workspace.currentState?.openSearch(),
              child: StudioScope(
                crew: model.crew,
                host: workspace,
                // What Tab goes to comes into view whichever way it lies;
                // Flutter's own way scrolls with the key alone.
                child: FocusTraversalGroup(
                  policy: ReadingOrderTraversalPolicy(
                    requestFocusCallback: rawFocusInView,
                  ),
                  child: child!,
                ),
              ),
            ),
          ),
        ),
        home: _Workspace(key: workspace, model: model),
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

const _own = StintPalette('look', Color(0xff415f91), label: 'Look’s own');
final stintMaterialPalettes = StintAccent.palettesAfter(_own);

/// The theme for palette [accent], one of [stintMaterialPalettes] (the
/// look's own seed for any other id).
ThemeData stintMaterialTheme(
  String? accent,
  Brightness brightness, {
  bool compact = false,
  TargetPlatform? platform,
}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: StintAccent.values.asNameMap()[accent]?.color ?? _own.swatch,
    brightness: brightness,
  );
  return ThemeData(
    platform: platform,
    colorScheme: scheme,
    visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
    // Elevation is a tone here: what is nearer to the reader is lighter.
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: scheme.primary,
      textColor: scheme.onPrimary,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// The colours a host's palette menu draws for palette [accent]: the
/// theme's primary, its container and the surface under them.
List<Color> stintMaterialSwatches(String accent, Brightness brightness) {
  final scheme = stintMaterialTheme(accent, brightness).colorScheme;
  return [scheme.primary, scheme.primaryContainer, scheme.surface];
}
