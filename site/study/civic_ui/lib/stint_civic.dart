import 'package:civic_ui/civic_parts.dart' show CivicSpinnerArc;
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

import 'design/theme.dart';

part 'src/service.dart';
part 'src/today.dart';
part 'src/tasks.dart';
part 'src/projects.dart';
part 'src/task_form.dart';
part 'src/fields.dart';
part 'src/timesheet.dart';
part 'src/report.dart';

/// Stint's frame in a wide window: its places, its list and a task stand
/// side by side, so the masthead and every page share a frame as wide as a
/// page's content grows, not a single column's 960.
const double _frame = CivicLayout.maxContentWidth;

/// Opens the Fieldwork Studio service in Civic's bundled typefaces.
Future<Widget> openStintCivic(StintLaunch launch) async {
  await civicLoadFonts();
  return StintCivic(launch: launch);
}

class StintCivic extends StatefulWidget {
  const StintCivic({
    super.key,
    this.launch = const StintLaunch(),
    this.repository,
  });
  final StintLaunch launch;
  final StintRepository? repository;
  @override
  State<StintCivic> createState() => _StintCivicState();
}

class _StintCivicState extends State<StintCivic> {
  late final service = StintController(
    widget.repository ?? widget.launch.createRepository(),
    launch: widget.launch,
    palettes: _palettes,
  )..refresh();
  final home = GlobalKey<_ServiceState>();
  @override
  void dispose() {
    service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: service.settings,
    builder: (_, _) {
      final p = service.settings;
      CivicThemeData themed(Brightness brightness) =>
          siteTheme(p.preset, p.accent, brightness);
      return CivicApp(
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
        localizationsDelegates: const [_CivicWordsDelegate()],
        home: _Service(key: home, controller: service),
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
            child: RawCommandShortcut(
              onOpen: () => home.currentState?.commands(),
              child: CallbackShortcuts(
                bindings: {
                  for (final mac in [false, true])
                    SingleActivator(
                      LogicalKeyboardKey.keyS,
                      meta: mac,
                      control: !mac,
                    ): () =>
                        home.currentState?.save(),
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

/// Civic's own words in Stint's languages, over ui_core's where it has them.
class _CivicWordsDelegate extends LocalizationsDelegate<CivicLocalizations> {
  const _CivicWordsDelegate();
  @override
  bool isSupported(Locale l) =>
      StintLanguage.locales.any((s) => s.languageCode == l.languageCode);
  @override
  Future<CivicLocalizations> load(Locale l) => SynchronousFuture(
    l.languageCode == 'en'
        ? const CivicLocalizations()
        : _StintCivicWords(
            StintWords(StintLanguage.forCode(l.languageCode)),
            RawWidgetsLocalizations.forLocale(l),
          ),
  );
  @override
  bool shouldReload(_CivicWordsDelegate old) => false;
}

class _StintCivicWords extends CivicLocalizations {
  const _StintCivicWords(this.words, this.shared);
  final StintWords words;
  final RawWidgetsLocalizations shared;
  @override
  String get reorderGripHint => words.dragToMove;
  @override
  String pageOf(int page, int count) => shared.positionLabel(page, count);
  @override
  String stepOf(int step, int count) => shared.tourStepLabel(step, count);
  @override
  String avatarsLabel(List<String> shown, int others) => others == 0
      ? shown.join(shared.listSeparator)
      : super.avatarsLabel(shown, others);
}

final _palettes = [
  for (final palette in sitePalettes)
    StintPalette(palette.id, palette.swatches.first, label: palette.label),
];
