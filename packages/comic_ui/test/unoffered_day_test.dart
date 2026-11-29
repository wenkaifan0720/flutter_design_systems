// A day the calendar doesn't offer stands at least as far from the days that can be chosen as Material's disabled
// day does (onSurface at 38%), in every palette, by day and by night, in the date picker and the calendar alike. It
// was printed in the second ink and screened: 2.0 to 3.5:1 off the chosen days in the picker, 1.3:1 in the calendar,
// against Material's 6.1 by day and 3.8 by night. Lower visibility is fine; it still reads on its ground.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as m;

const _root = Key('root');
const _ratio = 3.0;

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _cr(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

Color _px(ByteData b, int w, int x, int y) {
  final o = (y * w + x) * 4;
  return Color.fromARGB(
    255,
    b.getUint8(o),
    b.getUint8(o + 1),
    b.getUint8(o + 2),
  );
}

/// A day's number as printed: the ground round it (its commonest pixel) and its ink (the pixel in it farthest from
/// the ground).
({Color ink, Color ground}) _number(
  WidgetTester tester,
  ByteData b,
  int w,
  String day,
) {
  final r = tester.getRect(find.text(day));
  final counts = <int, int>{};
  for (
    var x = (r.left * _ratio).floor() - 6;
    x <= (r.right * _ratio).ceil() + 6;
    x++
  ) {
    for (final y in [
      (r.top * _ratio).floor() - 4,
      (r.bottom * _ratio).ceil() + 4,
    ]) {
      final p = _px(b, w, x, y).toARGB32();
      counts[p] = (counts[p] ?? 0) + 1;
    }
  }
  final ground = Color(
    counts.entries.reduce((a, c) => c.value > a.value ? c : a).key,
  );
  var ink = ground;
  for (var x = (r.left * _ratio).floor(); x <= (r.right * _ratio).ceil(); x++) {
    for (
      var y = (r.top * _ratio).floor();
      y <= (r.bottom * _ratio).ceil();
      y++
    ) {
      final p = _px(b, w, x, y);
      if (_cr(p, ground) > _cr(ink, ground)) ink = p;
    }
  }
  return (ink: ink, ground: ground);
}

/// How far apart an offered day (the 19th) and one not offered (the 21st) print, and the latter on its ground.
Future<({double apart, double onGround})> _measure(
  WidgetTester tester,
  Widget child,
) async {
  tester.view.physicalSize = const Size(500, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(key: _root, child: child));
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_root),
  );
  final image = (await tester.runAsync(
    () => boundary.toImage(pixelRatio: _ratio),
  ))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final w = image.width;
  image.dispose();
  final on = _number(tester, bytes, w, '19'),
      off = _number(tester, bytes, w, '21');
  return (apart: _cr(on.ink, off.ink), onGround: _cr(off.ink, off.ground));
}

final _first = DateTime(2026),
    _last = DateTime(2026, 3, 20),
    _today = DateTime(2026, 3, 10);

void main() {
  setUpAll(() async => comicLoadFonts());
  final material = <Brightness, double>{};
  for (final b in Brightness.values) {
    testWidgets(
      'Material\'s disabled day by ${b == Brightness.light ? 'day' : 'night'}',
      (tester) async {
        final theme = m.ThemeData(brightness: b);
        final got = await _measure(
          tester,
          m.MaterialApp(
            theme: theme,
            home: m.Material(
              color: theme.colorScheme.surfaceContainerHigh,
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 360,
                  child: m.CalendarDatePicker(
                    initialDate: _today,
                    currentDate: _today,
                    firstDate: _first,
                    lastDate: _last,
                    onDateChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        material[b] = got.apart;
        expect(got.apart, greaterThan(3), reason: 'Material\'s own, the bar');
      },
    );
    for (final preset in ComicThemeData.presets) {
      for (final part in ['date picker', 'calendar']) {
        testWidgets(
          '$preset $part by ${b == Brightness.light ? 'day' : 'night'}: a day not offered stands apart',
          (tester) async {
            final days = RawCalendarController(
              firstDate: _first,
              lastDate: _last,
              initialMonth: DateTime(2026, 3),
            );
            addTearDown(days.dispose);
            final got = await _measure(
              tester,
              m.MaterialApp(
                localizationsDelegates: const [
                  RawWidgetsLocalizations.delegate,
                  ComicLocalizations.delegate,
                ],
                home: ComicHost(
                  light: ComicThemeData.preset(preset, Brightness.light),
                  dark: ComicThemeData.preset(preset, Brightness.dark),
                  brightness: b,
                  child: Builder(
                    builder: (context) => ColoredBox(
                      color: ComicTheme.of(context).colors.card,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: 360,
                          child: part == 'date picker'
                              ? ComicDatePicker(
                                  currentDate: _today,
                                  firstDate: _first,
                                  lastDate: _last,
                                  onChanged: (_) {},
                                )
                              : ComicCalendar(
                                  controller: days,
                                  onChanged: (_) {},
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(
              got.apart,
              greaterThanOrEqualTo(material[b]!),
              reason:
                  'the 21st stands ${got.apart.toStringAsFixed(2)}:1 off the 19th; Material\'s '
                  '${material[b]!.toStringAsFixed(2)}:1',
            );
            expect(
              got.onGround,
              greaterThanOrEqualTo(2),
              reason: 'it still reads: ${got.onGround.toStringAsFixed(2)}:1',
            );
          },
        );
      }
    }
  }
}
