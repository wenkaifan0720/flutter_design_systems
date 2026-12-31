import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:frosted_ui/frosted_parts.dart'
    show FrostedFocusRing, FrostedPresence;
import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/kit.dart';
part 'src/files.dart';
part 'src/crew_look.dart';
part 'src/talk.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

final _faces = Future.wait([
  frostedLoadFonts(),
  (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
        rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
      ))
      .load(),
]);

/// Loads the faces before either the standalone study or the documentation
/// site's embed opens.
Future<Widget> openStintFrosted(StintLaunch launch) async {
  await _faces;
  return StintFrosted(launch: launch);
}

/// Fieldwork Studio’s task list and timesheet in Frosted.
class StintFrosted extends StatefulWidget {
  /// Opens the study at [launch], optionally using an existing [repository].
  const StintFrosted({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  /// Initial place, locale and appearance.
  final StintLaunch launch;

  /// Storage shared with a test or the embedding application.
  final StintRepository? repository;
  @override
  State<StintFrosted> createState() => _StintFrostedState();
}

class _StintFrostedState extends State<StintFrosted> {
  late final c = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final workspace = GlobalKey<_WorkspaceState>();
  bool comfortable = false;
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c.settings,
    builder: (_, _) {
      final s = c.settings;
      final density = s.compact
          ? FrostedDensity.compact
          : comfortable
          ? FrostedDensity.comfortable
          : FrostedDensity.standard;
      // Every button, field and choice has one height on a page: 40 for a
      // pointer, 44 where a finger may come.
      final height = FrostedBreakpoints.isWide(context) ? 40.0 : 44.0;
      FrostedThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(context, s.preset, s.accent, brightness);
        return theme.copyWith(
          density: density,
          controlHeights: FrostedControlHeights(medium: height, large: height),
          components: theme.components.copyWith(
            // The small ones in a sheet's head and in a drop place too.
            button: FrostedStyle(
              textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 14)),
              minimumSize: WidgetStatePropertyAll(
                Size(0, density.height(height)),
              ),
            ).merge(theme.components.button),
            iconButton: FrostedStyle(
              minimumSize: WidgetStatePropertyAll(
                Size.square(density.height(height)),
              ),
            ).merge(theme.components.iconButton),
          ),
        );
      }

      return FrostedApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (s.appearance) {
          Appearance.system => null,
          Appearance.light => Brightness.light,
          Appearance.dark => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: s.language.locale,
        supportedLocales: StintLanguage.locales,
        builder: (ctx, child) => StintTapTargets(
          settings: s,
          child: MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: s.scale == null
                  ? MediaQuery.textScalerOf(ctx)
                  : TextScaler.linear(s.scale!),
            ),
            child: RawCommandShortcut(
              onOpen: () => workspace.currentState?.openSearch(),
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
                child: StudioScope(
                  crew: c.crew,
                  host: workspace,
                  child: child!,
                ),
              ),
            ),
          ),
        ),
        home: _Workspace(
          key: workspace,
          c: c,
          density: density,
          chooseDensity: (v) => s.update(() {
            comfortable = v == FrostedDensity.comfortable;
            s.compact = v == FrostedDensity.compact;
          }),
        ),
      );
    },
  );
}

class _Workspace extends StatefulWidget {
  const _Workspace({
    super.key,
    required this.c,
    required this.density,
    required this.chooseDensity,
  });
  final StintController c;
  final FrostedDensity density;
  final ValueChanged<FrostedDensity> chooseDensity;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
