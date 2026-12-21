import 'design/theme.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ledger_ui/ledger_parts.dart'
    show
        LedgerPressable,
        LedgerPressRole,
        LedgerShellDestination,
        LedgerShellDestinations,
        LedgerSideInset,
        LedgerBarSlot,
        LedgerBarSlotScope;
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

part 'src/book.dart';
part 'src/today.dart';
part 'src/projects.dart';
part 'src/register.dart';
part 'src/record.dart';
part 'src/time_preferences.dart';
part 'src/report.dart';
part 'src/localizations.dart';

/// Opens the studio register with Ledger's bundled typefaces.
Future<Widget> openStintLedger(StintLaunch launch) async {
  await ledgerLoadFonts();
  return StintLedger(launch: launch);
}

class StintLedger extends StatefulWidget {
  const StintLedger({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintLedger> createState() => _LedgerAppState();
}

class _LedgerAppState extends State<StintLedger> {
  late final c = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final book = GlobalKey<_BookState>();
  bool comfortable = false;
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c.settings,
    builder: (ctx, _) {
      final p = c.settings;
      final density = p.compact
          ? LedgerDensity.compact
          : comfortable
          ? LedgerDensity.comfortable
          : LedgerDensity.standard;
      LedgerThemeData themed(Brightness brightness) {
        final theme = siteTheme(p.preset, p.accent, brightness);
        if (p.compact) return theme.copyWith(density: RawDensity.compact);
        if (comfortable) return theme.copyWith(density: RawDensity.comfortable);
        return theme;
      }

      return LedgerApp(
        currency: 'USD',
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (p.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: p.language.locale,
        supportedLocales: StintLanguage.locales,
        localizationsDelegates: const [_StintControlsDelegate()],
        home: _Book(
          key: book,
          controller: c,
          density: density,
          onDensity: (d) => p.update(() {
            p.compact = d == LedgerDensity.compact;
            comfortable = d == LedgerDensity.comfortable;
          }),
        ),
        builder: (ctx, child) => StintTapTargets(
          settings: p,
          child: MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              // Stint writes its times on the 24-hour clock.
              alwaysUse24HourFormat: true,
              textScaler: p.scale == null
                  ? MediaQuery.textScalerOf(ctx)
                  : TextScaler.linear(p.scale!),
            ),
            child: CallbackShortcuts(
              bindings: {
                for (final meta in [false, true]) ...{
                  SingleActivator(
                    LogicalKeyboardKey.keyK,
                    meta: meta,
                    control: !meta,
                  ): () =>
                      book.currentState?.palette(),
                  SingleActivator(
                    LogicalKeyboardKey.keyS,
                    meta: meta,
                    control: !meta,
                  ): () =>
                      book.currentState?.save(),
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

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
