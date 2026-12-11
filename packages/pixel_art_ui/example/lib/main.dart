// The Pixel gallery. The URL query picks the sheet and its settings:
//   s=states|today|reading|langs|inputs|pickers|overlays|toast|dialog|menu|field
//   open=sheet|side|actions|tour (with s=overlays)
//   night=1  lang=ar (Arabic, right to left)  ts=2 (text size)
//   fx=full|quiet|plain  font=plain (a smooth body face)  form=phone|desktop
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'sheets/actions.dart';
import 'sheets/charts.dart';
import 'sheets/containers.dart';
import 'sheets/feedback.dart';
import 'sheets/inputs.dart';
import 'sheets/navigation.dart';
import 'sheets/sliders.dart';
import 'sheets/langs.dart';
import 'sheets/overlay_parts.dart';
import 'sheets/overlays.dart';
import 'sheets/pickers.dart';
import 'sheets/reading.dart';
import 'sheets/states.dart';
import 'stint/today.dart';

void main() => runApp(Gallery(query: Uri.base.queryParameters));

/// The gallery app.
class Gallery extends StatelessWidget {
  /// The gallery for [query].
  const Gallery({super.key, required this.query});

  /// The URL's query.
  final Map<String, String> query;

  @override
  Widget build(BuildContext context) {
    final q = query;
    final ar = q['lang'] == 'ar';
    final night = q['night'] == '1';
    final ts = double.tryParse(q['ts'] ?? '') ?? 1;
    final effects =
        PixelEffects.values.asNameMap()[q['fx']] ?? PixelEffects.full;
    final plain = q['font'] == 'plain';
    PixelThemeData themed(PixelThemeData t) =>
        plain ? t.copyWith(textTheme: PixelTextTheme.plain('Roboto')) : t;
    final sheet = q['s'] ?? 'states';
    final app = PixelApp(
      title: 'Pixel',
      debugShowCheckedModeBanner: false,
      brightness: night ? Brightness.dark : Brightness.light,
      effects: effects,
      theme: themed(PixelThemeData.day()),
      darkTheme: themed(PixelThemeData.night()),
      locale: Locale(ar ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: _Page(
        sheet: sheet,
        desktop: q['form'] == 'desktop',
        open: q['open'],
      ),
    );
    return MediaQuery.fromView(
      view: View.of(context),
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(ts)),
          child: app,
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.sheet, required this.desktop, this.open});
  final String sheet;
  final bool desktop;
  final String? open;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    Widget scroll(Widget child) => SingleChildScrollView(
      padding: EdgeInsets.all(grid.art(12)),
      child: Align(alignment: AlignmentDirectional.topStart, child: child),
    );
    return switch (sheet) {
      'today' => TodayScreen(desktop: desktop),
      'actions' => scroll(const ActionsSheet()),
      'containers' => scroll(const ContainersSheet()),
      'feedback' => scroll(const FeedbackSheet()),
      'sliders' => scroll(const SlidersSheet()),
      'charts' => scroll(const ChartsSheet()),
      'navigation' => scroll(const NavigationSheet()),
      'reading' => scroll(const ReadingSheet()),
      'langs' => scroll(const LangsSheet()),
      'inputs' => scroll(const InputsSheet()),
      'pickers' => scroll(const PickersSheet()),
      'overlays' => OverlayPartsSheet(open: open),
      'toast' || 'dialog' || 'menu' || 'field' => OverlaySheet(kind: sheet),
      _ => scroll(const StatesSheet()),
    };
  }
}
