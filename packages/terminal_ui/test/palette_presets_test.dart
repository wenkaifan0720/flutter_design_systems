// Terminal's colour API on ui_core's palette maths, by day and by night, in
// Terminal's own palette and in the five the docs site shows beside it, kept
// here as fixtures of an app's own (test/palettes.dart): an app's colours are
// drawn as given, the theme's own roles are derived from them, and a page
// drawn in each palette builds.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'palettes.dart';

void main() {
  test('six palettes, the first Terminal\'s own', () {
    expect(termPalettes, hasLength(6));
    expect({for (final p in termPalettes) p.id}, hasLength(6));
    expect(termPalettes.first, TermThemeData.defaultPalette);
    for (final b in Brightness.values) {
      final own = TermThemeData.of(b);
      final standard = termPreset('standard', b);
      expect(standard.background, own.background);
      expect(standard.foreground, own.foreground);
      expect(standard.accent, own.accent);
    }
  });

  for (final id in termPalettes.map((p) => p.id)) {
    for (final b in Brightness.values) {
      test(
        '$id by ${b == Brightness.dark ? 'night' : 'day'} draws its own colours',
        () {
          final t = termPreset(id, b);
          expect(t.brightness, b);
          expect(t.dim, t.palette.brightBlack);
          if (const {'mono', 'phosphor', 'amber'}.contains(id)) {
            // One ink: a state reads by its shape alone.
            for (final c in [
              t.accent,
              t.success,
              t.danger,
              t.warning,
              t.info,
            ]) {
              expect(c, t.foreground);
            }
          }
        },
      );
    }
  }

  test('the six look apart, by day and by night', () {
    for (final b in Brightness.values) {
      final seen = {
        for (final id in termPalettes.map((p) => p.id))
          (termPreset(id, b).background, termPreset(id, b).accent),
      };
      expect(seen, hasLength(6));
    }
  });

  test('a brand colour is drawn as given', () {
    for (final (palette, b, brand) in [
      (TermPalette.night, Brightness.dark, const Color(0xFF0A7D4F)),
      (TermPalette.paper, Brightness.light, const Color(0xFF7DD3FC)),
      (TermPalette.night, Brightness.dark, const Color(0xFF6CCFD8)),
    ]) {
      final t = TermThemeData.from(palette, brightness: b, accent: brand);
      expect(t.accent, brand);
      expect(t.onAccent, anyOf(t.background, t.foreground));
    }
  });

  test(
    "another palette's colours are drawn as given, its frame derived from them",
    () {
      final palette = TermPalette.night.copyWith(
        background: const Color(0xFF20242A),
        cyan: const Color(0xFF2B8A94),
      );
      final t = TermThemeData.from(palette);
      expect(t.accent, palette.cyan);
      expect(t.dim, palette.brightBlack);
      expect(t.rule, Color.lerp(palette.background, palette.brightBlack, 0.7));
      expect(t.dimOnShade, t.dim);
      expect(t.dimOnFill, t.dim);
    },
  );

  test("Terminal's own screens keep their dim words on a shade and a fill", () {
    final night = TermThemeData.dark(), paper = TermThemeData.light();
    expect(night.dimOnShade, const Color(0xFF9097A2));
    expect(night.dimOnFill, const Color(0xFF979EA9));
    expect(paper.dimOnShade, const Color(0xFF55575D));
    expect(paper.dimOnFill, const Color(0xFF515358));
    final own = night.copyWith(dimOnShade: const Color(0xFFFF0000));
    expect(own.dimOnShade, const Color(0xFFFF0000));
    expect(TermThemeData.lerp(night, paper, 1).dimOnShade, paper.dimOnShade);
  });

  testWidgets('a page builds in each palette, by day and by night', (
    tester,
  ) async {
    for (final id in termPalettes.map((p) => p.id)) {
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: TermTheme(
              data: termPreset(id, b),
              child: TermButton(label: const Text('deploy'), onPressed: () {}),
            ),
          ),
        );
        expect(find.text('deploy'), findsOneWidget, reason: '$id ${b.name}');
      }
    }
  });
}
