// Ledger's palettes: six presets, each read by day and by lamplight, and an app's own colours through
// LedgerThemeData.from, whose night is the same book turned (a dark paper in the paper's hue, its cream for the ink, the
// accent at the nearest tone that reads), with any of the three given instead.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palette_fixtures.dart';

const _paper = Color(0xFFF4EFE6);
const _ink = Color(0xFF1F2A2E);
const _accent = Color(0xFF2F6B4F);

LedgerThemeData _from(
  Brightness? b, {
  Color? nightPaper,
  Color? nightInk,
  Color? nightAccent,
}) => LedgerThemeData.from(
  paper: _paper,
  text: _ink,
  accent: _accent,
  brightness: b,
  darkPaper: nightPaper,
  darkText: nightInk,
  darkAccent: nightAccent,
);

void main() {
  test('six palettes, the source first, each a book whose swatches are its seal and paper', () {
    final palettes = testPalettes;
    expect(palettes, hasLength(6));
    expect(palettes.first.id, 'quire');
    expect({for (final p in palettes) p.id}, hasLength(6));
    expect({for (final p in palettes) p.label}, hasLength(6));
    for (final p in palettes) {
      for (final b in Brightness.values) {
        final t = testTheme(p.id, b);
        expect(p.swatchesFor(b), [
          t.accent,
          t.background,
        ], reason: '${p.id} ${b.name}');
        expect(t.brightness, b);
        final id = p.id;
        expect(t.brightness, b);
        expect(
          t.background.computeLuminance() < t.textPrimary.computeLuminance(),
          b == Brightness.dark,
          reason: '$id ${b.name}: a night paper under a light ink',
        );
      }
    }
  });

  test(
    "an app's own palette is its accent on its paper, by day and by night",
    () {
      const own = RawNamedPalette(
        id: 'moss',
        label: 'Moss',
        swatches: [Color(0xFF3F6B2A), Color(0xFFF1F0E6)],
        darkSwatches: [Color(0xFF9CC78A), Color(0xFF151A12)],
      );
      final day = LedgerThemeData.fromPalette(own, Brightness.light);
      final night = LedgerThemeData.fromPalette(own, Brightness.dark);
      expect(day.background, const Color(0xFFF1F0E6));
      expect(day.accent, const Color(0xFF3F6B2A));
      expect(night.brightness, Brightness.dark);
      expect(night.background, const Color(0xFF151A12));
    },
  );

  test("from()'s night is a dark paper in the paper's hue", () {
    final night = _from(Brightness.dark);
    expect(night.brightness, Brightness.dark);
    expect(night.background.computeLuminance(), lessThan(.02));
    expect(night.textPrimary.computeLuminance(), greaterThan(.7));
    // The paper's hue, its chroma held low: a cream page's night is a warm charcoal.
    final paperHue = RawHct.fromColor(_paper).hue;
    final nightHue = RawHct.fromColor(night.background).hue;
    final apart = ((paperHue - nightHue + 540) % 360) - 180;
    expect(apart.abs(), lessThan(25));
    // The accent's own hue, at a tone that reads on the night papers.
    final accentApart =
        ((RawHct.fromColor(_accent).hue -
                RawHct.fromColor(night.accentText).hue +
                540) %
            360) -
        180;
    expect(accentApart.abs(), lessThan(12));
  });

  test('a night book given as such stays as given, and turns to its day', () {
    final night = LedgerThemeData.from(
      paper: const Color(0xFF1A1815),
      text: const Color(0xFFEEE8DC),
      accent: const Color(0xFF6FAA8C),
    );
    expect(night.brightness, Brightness.dark);
    expect(night.background, const Color(0xFF1A1815));
    final day = LedgerThemeData.from(
      paper: const Color(0xFF1A1815),
      text: const Color(0xFFEEE8DC),
      accent: const Color(0xFF6FAA8C),
      brightness: Brightness.light,
    );
    expect(day.brightness, Brightness.light);
    expect(day.background.computeLuminance(), greaterThan(.8));
  });

  test(
    'a night paper, ink or accent given takes the place of the derived one',
    () {
      const navy = Color(0xFF131A23);
      const ivory = Color(0xFFEAE6DC);
      const sea = Color(0xFF8DC6A8);
      final night = _from(
        Brightness.dark,
        nightPaper: navy,
        nightInk: ivory,
        nightAccent: sea,
      );
      expect(night.background, navy);
      expect(night.textPrimary, ivory);
      expect(night.accent, sea);
      // By day they are not read.
      expect(_from(Brightness.light, nightPaper: navy).background, _paper);
    },
  );

  test('the ink given is drawn as given, whatever its paper', () {
    // A brand's black paper with the house's slate ink, and a white paper
    // with a pale grey ink: each book on its own side keeps its ink.
    for (final (paper, ink) in const [
      (Color(0xFF111111), Color(0xFF141A1F)),
      (Color(0xFFFFFFFF), Color(0xFFE6E6E6)),
    ]) {
      final t = LedgerThemeData.from(
        paper: paper,
        text: ink,
        accent: const Color(0xFFC9A227),
      );
      expect(t.textPrimary, ink, reason: '$paper, $ink');
    }
    expect(_from(Brightness.light).textPrimary, _ink);
  });

  test("from()'s raised paper stands half way to white by day, as the quire's does", () {
    final day = _from(Brightness.light);
    expect(day.surface, Color.lerp(_paper, const Color(0xFFFFFFFF), .5));
    // By lamplight it is the paper a step toward the ink.
    final night = _from(Brightness.dark);
    expect(night.surface, Color.lerp(night.background, night.textPrimary, .06));
  });

  test("from()'s second ink stands darker than its third by day, lighter by lamplight", () {
    final day = _from(Brightness.light);
    final night = _from(Brightness.dark);
    double lum(Color c) => c.computeLuminance();
    expect(lum(day.textSecondary), lessThan(lum(day.textTertiary)));
    expect(lum(night.textSecondary), greaterThan(lum(night.textTertiary)));
  });

  testWidgets('the host takes a theme and blends to another', (tester) async {
    late LedgerThemeData seen;
    Widget host(RawNamedPalette palette) => Directionality(
      textDirection: TextDirection.ltr,
      child: LedgerHost(
        currency: 'USD',
        brightness: Brightness.light,
        theme: testTheme(palette.id, Brightness.light),
        child: Builder(
          builder: (context) {
            seen = LedgerTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    final from = testPalettes[0];
    final to = testPalettes[2];
    await tester.pumpWidget(host(from));
    expect(seen.accent, testTheme(from.id, Brightness.light).accent);
    await tester.pumpWidget(host(to));
    await tester.pump(LedgerMotion.standard.slowDuration ~/ 2);
    final a = testTheme(from.id, Brightness.light).accent;
    final b = testTheme(to.id, Brightness.light).accent;
    expect(seen.accent, isNot(a));
    expect(seen.accent, isNot(b));
    await tester.pumpAndSettle();
    expect(seen.accent, b);
  });
}
