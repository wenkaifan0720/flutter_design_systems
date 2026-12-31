import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:ledger_ui/ledger_parts.dart'
    show
        LedgerOptionLabel,
        LedgerPaperPainter,
        LedgerPressRole,
        LedgerPressStates,
        LedgerPressable,
        LedgerShellDestination,
        LedgerShellDestinations,
        LedgerSideInset;
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/side.dart';
part 'src/page.dart';
part 'src/kit.dart';
part 'src/marks.dart';
part 'src/files.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/time.dart';

/// Loads Ledger's bundled typefaces before a host app mounts its study.
Future<Widget> openStintLedger(StintLaunch launch) async {
  await ledgerLoadFonts();
  return StintLedger(launch: launch);
}

/// Stint in Ledger. A host app can load this library deferred and mount this
/// widget.
class StintLedger extends StatefulWidget {
  const StintLedger({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintLedger> createState() => _AppState();
}

class _AppState extends State<StintLedger> {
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
      LedgerThemeData themed(Brightness brightness) {
        final theme = siteThemeOn(
          context,
          prefs.preset,
          prefs.accent,
          brightness,
        );
        return _sized(
          prefs.compact ? theme.copyWith(density: RawDensity.compact) : theme,
        );
      }

      return LedgerApp(
        currency: 'USD',
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (prefs.appearance) {
          Appearance.system => null,
          Appearance.light => Brightness.light,
          Appearance.dark => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: prefs.language.locale,
        supportedLocales: StintLanguage.locales,
        home: _Workspace(key: workspace, model: model),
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
