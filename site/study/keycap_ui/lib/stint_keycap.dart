import 'package:flutter/foundation.dart' show SynchronousFuture;

import 'dart:math' show max;
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:keycap_ui/keycap_parts.dart' show KeycapToggleKey;
import 'package:keycap_ui/keycap_ui.dart';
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

/// Opens the standalone app and the documentation site's embed with the same
/// bundled face.
Future<Widget> openStintKeycap(StintLaunch launch) async {
  await keycapLoadFonts();
  return StintKeycap(launch: launch);
}

class StintKeycap extends StatefulWidget {
  const StintKeycap({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });

  final StintLaunch launch;
  final StintRepository? repository;

  @override
  State<StintKeycap> createState() => _StintKeycapState();
}

class _StintKeycapState extends State<StintKeycap> {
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
      Widget page(BuildContext _) => _Workspace(key: workspace, model: model);
      KeycapThemeData themed(Brightness brightness) {
        final theme = siteTheme(settings.preset, settings.accent, brightness);
        if (settings.compact) {
          return theme.copyWith(density: RawDensity.compact);
        }
        return theme;
      }

      return KeycapApp(
        theme: themed(Brightness.light),
        darkTheme: themed(Brightness.dark),
        brightness: switch (settings.appearance) {
          Appearance.system => null,
          Appearance.day => Brightness.light,
          Appearance.night => Brightness.dark,
        },
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        locale: settings.language.locale,
        supportedLocales: StintLanguage.locales,
        localizationsDelegates: const [_KeycapWordsDelegate()],
        // A pushed page (a task on a phone) is laid over the keyboard as
        // Keycap lays its pages.

        onGenerateInitialRoutes: (_) => [_root(page)],
        onGenerateRoute: (_) => _root(page),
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

Route<void> _root(WidgetBuilder builder) => PageRouteBuilder<void>(
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
  pageBuilder: (ctx, _, _) => builder(ctx),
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

// Keycap's own words in Stint's languages: a timeline step's state.
class _KeycapWordsDelegate extends LocalizationsDelegate<KeycapLocalizations> {
  const _KeycapWordsDelegate();
  @override
  bool isSupported(Locale l) =>
      StintLanguage.locales.any((s) => s.languageCode == l.languageCode);
  @override
  Future<KeycapLocalizations> load(Locale l) => SynchronousFuture(
    l.languageCode == 'en'
        ? const KeycapLocalizations()
        : _StintKeycapWords(StintWords(StintLanguage.forCode(l.languageCode))),
  );
  @override
  bool shouldReload(_KeycapWordsDelegate old) => false;
}

class _StintKeycapWords extends KeycapLocalizations {
  const _StintKeycapWords(this.words);
  final StintWords words;
  @override
  String get doneLabel => words.stepDone;
  @override
  String get underWayLabel => words.stepUnderWay;
  @override
  String get toComeLabel => words.stepToCome;
  // A row's box is named by its row alone, as Keycap does in a language it
  // has no words for.
  @override
  String? selectRowLabel(String? row) => row;
}
