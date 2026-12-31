import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The glass of a compact date picker on a phone comes and goes as Apple's (films of iOS 27, picture by picture): it is all of it scaled, its foot
// cuts the calendar off, and its glass is gone before its words.
void main() {
  SceneBinding.instance;
  setUpAll(loadGlass);
  const size = Size(390, 844);

  final capsule = find.text('Nov 20, 2026'),
      day = find.text('20'),
      glass = find.ancestor(of: day, matching: find.byType(Glass));

  Future<void> page(WidgetTester t, double top, {bool calm = false}) async {
    await ready(t, size: size);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: calm),
        child: GlassApp(
          home: ColoredBox(
            color: const Color(0xFFF2F2F7),
            child: Stack(
              children: [
                Positioned(
                  right: 32,
                  top: top,
                  child: GlassDatePicker(
                    value: DateTime(2026, 11, 20),
                    currentDate: DateTime(2026, 11, 26),
                    onChanged: (_) {},
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2028),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Where the glass and the chosen day lie in each picture as it closes, while there is any of it.
  Future<List<({Rect glass, Rect day})>> closes(WidgetTester t) async {
    await t.tapAt(const Offset(30, 30));
    final all = <({Rect glass, Rect day})>[];
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (glass.evaluate().isEmpty) break;
      all.add((glass: t.getRect(glass), day: t.getRect(day)));
    }
    return all;
  }

  for (final (name, top, under) in [
    ('over its capsule', 600.0, false),
    ('under its capsule', 120.0, true),
  ]) {
    testWidgets('$name it folds back into the middle of it', (t) async {
      await page(t, top);
      final at = t.getCenter(capsule).dx;
      await t.tap(capsule);
      await t.pumpAndSettle();
      final whole = t.getRect(glass), own = t.getRect(day);
      expect(whole.center.dy > top, under);
      final all = await closes(t);
      final moves = all.where((it) => it.glass.width < whole.width - .5);
      // Apple's takes ten pictures of a sixtieth of a second.
      expect(moves.length, greaterThan(9));
      var last = 1.0;
      for (final it in moves) {
        final k = it.glass.width / whole.width,
            edge = under ? it.glass.top : it.glass.bottom;
        expect(k, lessThan(last));
        last = k;
        expect(it.glass.height, closeTo(whole.height * k * k, .5));
        expect(edge, closeTo(under ? whole.top : whole.bottom, .5));
        expect(it.glass.left, closeTo(at + (whole.left - at) * k, .5));
        // The calendar hangs from the top of the glass.
        expect(
          it.day.top - it.glass.top,
          closeTo((own.top - whole.top) * k, .5),
        );
      }
      expect(last, lessThan(.3));
    });
  }

  testWidgets('it opens the same way, a little past its size', (t) async {
    await page(t, 600);
    await t.tap(capsule);
    final wide = <double>[], high = <double>[];
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (glass.evaluate().isEmpty) continue;
      wide.add(t.getSize(glass).width == 0 ? 0 : t.getRect(glass).width);
      high.add(t.getRect(glass).height);
    }
    final whole = t.getRect(glass);
    expect(
      wide.reduce((a, b) => a > b ? a : b) / whole.width,
      closeTo(1.012, .008),
    );
    for (final (i, w) in wide.indexed) {
      final k = w / whole.width;
      if (k > 0 && k < 1) expect(high[i], closeTo(whole.height * k * k, .5));
    }
  });

  testWidgets('with less motion it only fades', (t) async {
    await page(t, 600, calm: true);
    await t.tap(capsule);
    await t.pumpAndSettle();
    final whole = t.getRect(glass);
    for (final it in await closes(t)) {
      if (it.glass.isEmpty) continue;
      expect(it.glass, whole);
    }
  });
}
