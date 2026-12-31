import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:keycap_ui/keycap_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/kit.dart';
part 'src/answers.dart';
part 'src/pieces.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads Keycap's typeface before a host app mounts its study.
Future<Widget> openStintKeycap(StintLaunch launch) async {
  await keycapLoadFonts();
  return StintKeycap(launch: launch);
}

/// Stint in Keycap. A host app can load this library deferred and mount
/// this widget.
class StintKeycap extends StatefulWidget {
  const StintKeycap({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintKeycap> createState() => _AppState();
}

class _AppState extends State<StintKeycap> {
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
      Widget home(BuildContext _) => _Workspace(key: workspace, model: model);
      KeycapThemeData themed(Brightness brightness) {
        final theme = _printedAlike(
          quietKeys(
            siteThemeOn(context, prefs.preset, prefs.accent, brightness),
          ),
        );
        // For a finger all that is pressed is 44 high, for a pointer 40.
        return switch (theme.density) {
          _ when prefs.compact => theme.copyWith(
            density: KeycapDensity.compact,
          ),
          KeycapDensity.standard => theme.copyWith(
            density: KeycapDensity.comfortable,
          ),
          _ => theme,
        };
      }

      return KeycapApp(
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
        onGenerateInitialRoutes: (_) => [_root(home)],
        onGenerateRoute: (_) => _root(home),
        builder: (context, child) => StintTapTargets(
          settings: prefs,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: prefs.scale == null
                  ? MediaQuery.textScalerOf(context)
                  : TextScaler.linear(prefs.scale!),
            ),
            child: StudioKeys(
              host: workspace,
              onSearch: () => workspace.currentState?.openSearch(),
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

Route<void> _root(WidgetBuilder builder) => PageRouteBuilder<void>(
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

/// [theme] with the words of its low keys where a full key has them. The package
/// leaves them in the middle of a low key, and Stint has both on one page.
KeycapThemeData _printedAlike(KeycapThemeData theme) {
  if (theme.legend == KeycapLegendPlacement.centred) return theme;
  final corner = KeycapButton.styleFrom(
    alignment: keycapLegendAlignment(theme),
    padding: keycapLegendPadding(theme, 18),
  );
  return theme.copyWith(
    buttonStyle: corner.merge(theme.buttonStyle),
    modifierButtonStyle: corner.merge(theme.modifierButtonStyle),
  );
}
