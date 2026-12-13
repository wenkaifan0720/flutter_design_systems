import 'package:hologram_ui/hologram_ui.dart';

import 'sheets/charts.dart';
import 'sheets/core.dart';
import 'sheets/data.dart';
import 'sheets/dates.dart';
import 'sheets/pickers.dart';
import 'sheets/navigation.dart';
import 'sheets/display.dart';
import 'sheets/forms.dart';
import 'sheets/overlays.dart';
import 'stage.dart';
import 'stint/today.dart';

/// The gallery: every part in its states, by night or by day, in each
/// effects preset. `?day`, `?preset=full|calm|plain`, `?dir=rtl` and
/// `?lang=ar` (Arabic samples, right to left) in the web address set the
/// first view, `?ts=2` doubles the text, `?palette=classic` draws the day in
/// deep ink. `?s=` picks a sheet: `today` (with `form=desktop`) is Stint's
/// Today; with none, the core parts.
/// The page's query (`?day&preset=full`), or on a device the same words
/// given as `--dart-define=HOLOGRAM_QUERY=day&preset=full`.
final Map<String, String> galleryQuery = {
  ...Uri.splitQueryString(const String.fromEnvironment('HOLOGRAM_QUERY')),
  ...Uri.base.queryParameters,
};

class HologramGalleryApp extends StatefulWidget {
  /// The gallery.
  const HologramGalleryApp({super.key});

  @override
  State<HologramGalleryApp> createState() => _HologramGalleryAppState();
}

class _HologramGalleryAppState extends State<HologramGalleryApp> {
  late bool _night = !galleryQuery.containsKey('day');
  late HologramEffects _effects = switch (galleryQuery['preset']) {
    'full' => HologramEffects.fullProjection,
    'plain' => HologramEffects.plain,
    _ => HologramEffects.calm,
  };
  final Map<String, String> _q = galleryQuery;
  late final bool _ar = _q['lang'] == 'ar';
  late final bool _rtl = _q['dir'] == 'rtl' || _ar;
  late final double _ts = double.tryParse(_q['ts'] ?? '') ?? 1;
  late final HologramThemeData? _day = _q['palette'] == 'classic'
      ? HologramThemeData.day(
          colors: HologramColors.day(style: HologramDayStyle.ink),
        )
      : null;

  @override
  Widget build(BuildContext context) {
    final app = HologramApp(
      title: 'Hologram',
      debugShowCheckedModeBanner: false,
      brightness: _night ? Brightness.dark : Brightness.light,
      theme: _day,
      effects: _effects,
      locale: Locale(_ar ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      builder: (context, child) => Directionality(
        textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: _q['part'] != null
          ? PartStage(part: _q['part']!)
          : switch (_q['s']) {
              'today' => TodayScreen(desktop: _q['form'] == 'desktop'),
              // One line per sheet, in the order of the component table.
              'navigation' => const NavigationSheet(),
              'overlays' => const OverlaysSheet(),
              'forms' => const FormsSheet(),
              'display' => const DisplaySheet(),
              'charts' => const ChartsSheet(),
              'dates' => const DatesSheet(),
              'data' => const DataSheet(),
              'pickers' => const PickersSheet(),
              _ => CoreSheet(
                night: _night,
                effects: _effects,
                onNight: (v) => setState(() => _night = v),
                onEffects: (v) => setState(() => _effects = v),
              ),
            },
    );
    if (_ts == 1) return app;
    return MediaQuery.fromView(
      view: View.of(context),
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(_ts)),
          child: app,
        ),
      ),
    );
  }
}
