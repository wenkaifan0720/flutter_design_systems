import 'dart:math' as math;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/workspace.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/detail.dart';
part 'src/time_settings.dart';
part 'src/report.dart';

/// The documentation site's and the standalone app's entry point, including
/// Brutal's Space Grotesk face.
Future<Widget> openStintBrutal(StintLaunch launch) async {
  await brutalLoadFonts();
  return StintBrutal(launch: launch);
}

class StintBrutal extends StatefulWidget {
  const StintBrutal({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintBrutal> createState() => _AppState();
}

class _AppState extends State<StintBrutal> {
  late final c = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final studio = GlobalKey<_StudioState>();
  bool comfortable = false;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c.settings,
    builder: (context, _) {
      final p = c.settings;
      final density = p.compact
          ? BrutalDensity.compact
          : comfortable
          ? BrutalDensity.comfortable
          : BrutalDensity.standard;
      BrutalThemeData themed(Brightness brightness) {
        final theme = siteTheme(p.preset, p.accent, brightness);
        if (p.compact) return theme.copyWith(density: RawDensity.compact);
        if (comfortable) return theme.copyWith(density: RawDensity.comfortable);
        return theme;
      }

      return BrutalApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (p.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        debugShowCheckedModeBanner: false,
        title: 'Stint',
        locale: p.language.locale,
        supportedLocales: StintLanguage.locales,
        localizationsDelegates: const [_ControlDelegate()],

        home: _Studio(
          key: studio,
          controller: c,
          density: density,
          onDensity: (d) => p.update(() {
            p.compact = d == BrutalDensity.compact;
            comfortable = d == BrutalDensity.comfortable;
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
                      studio.currentState?.palette(),
                  SingleActivator(
                    LogicalKeyboardKey.keyS,
                    meta: meta,
                    control: !meta,
                  ): () =>
                      studio.currentState?.save(),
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

class _ControlDelegate extends LocalizationsDelegate<BrutalLocalizations> {
  const _ControlDelegate();
  @override
  bool isSupported(Locale l) =>
      StintLanguage.locales.any((s) => s.languageCode == l.languageCode);
  @override
  Future<BrutalLocalizations> load(Locale l) => SynchronousFuture(
    l.languageCode == 'en'
        ? const BrutalLocalizations()
        : _StintControls(
            StintWords(StintLanguage.forCode(l.languageCode)),
            RawWidgetsLocalizations.forLocale(l),
          ),
  );
  @override
  bool shouldReload(_ControlDelegate old) => false;
}

class _StintControls extends BrutalLocalizations {
  const _StintControls(this.words, this.shared);
  final StintWords words;
  final RawWidgetsLocalizations shared;
  @override
  String rowCount(int count) => words.rowCount(count);
  @override
  String get doneLabel => words.done;
  @override
  String get paginationLabel => words.pages;
  @override
  String get selectPageLabel => words.selectPage;
  // A step progress's place and its steps' states, as Keycap's timeline says
  // them.
  @override
  String stepOf(int step, int count) => shared.tourStepLabel(step, count);
  @override
  String get currentLabel => words.stepUnderWay;
  @override
  String get toComeLabel => words.stepToCome;
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
