// KeycapColors.from moulds a brand's accent key in the colour as given, with
// white or the classic ink on it, whichever stands further from it; its words
// and focus are the brand's hue at a set tone (35 by day, 75 by night). A
// cream alpha tint leaves the night alphas a warm graphite at their own
// tones. A toast's action takes the colourway's toastAction.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

void main() {
  setUpAll(keycapLoadFonts);

  const brands = [
    Color(0xFF1F3A68), // navy
    Color(0xFF2E7D32), // green
    Color(0xFFC9A227), // gold
    Color(0xFF16807A), // teal
    Color(0xFFE91E63), // pink
  ];

  for (final b in Brightness.values) {
    for (final brand in brands) {
      final c = KeycapColors.from(brightness: b, accent: brand);
      final name = '${b.name}, #${brand.toARGB32().toRadixString(16)}';

      test('$name: the key is the colour given, its legend white or ink', () {
        expect(c.accent.top, brand);
        expect(
          c.accent.legend,
          anyOf(const Color(0xFFFFFFFF), KeycapColors.light.text),
        );
      });

      test("$name: its words and focus are the brand's hue at a set tone", () {
        final want = b == Brightness.dark ? 75.0 : 35.0;
        expect(RawHct.fromColor(c.accentText).tone, closeTo(want, 1));
        expect(c.focus, c.accentText);
        expect(
          RawHct.fromColor(c.accentText).hue,
          closeTo(RawHct.fromColor(brand).hue, 6),
        );
      });
    }

    test("${b.name}: a cream alpha tint keeps the alphas' tones", () {
      final own = b == Brightness.dark ? KeycapColors.dark : KeycapColors.light;
      final c = KeycapColors.from(
        brightness: b,
        alpha: const Color(0xFFF5E6C8),
      );
      for (final (part, mine, theirs) in [
        ('top', c.alpha.top, own.alpha.top),
        ('front', c.alpha.front, own.alpha.front),
      ]) {
        final hct = RawHct.fromColor(mine);
        expect(
          hct.tone,
          closeTo(RawHct.fromColor(theirs).tone, 1.5),
          reason: part,
        );
        // A dark tone holds little chroma: a warm graphite, not brown.
        if (hct.tone <= 40) expect(hct.chroma, lessThanOrEqualTo(6.5));
      }
    });
  }

  testWidgets("a toast's action takes the colourway's toastAction", (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: keycapPages,
        builder: (context, app) =>
            KeycapHost(brightness: Brightness.light, child: app!),
        home: Builder(
          builder: (context) => Center(
            child: KeycapButton(
              onPressed: () => showKeycapToast(
                context,
                const Text('Note moved'),
                actionLabel: const Text('Undo'),
                onAction: () {},
              ),
              child: const Text('Move'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Move'));
    await tester.pump(const Duration(milliseconds: 600));
    final words =
        tester.widget<Text>(find.text('Undo')).style?.color ??
        DefaultTextStyle.of(tester.element(find.text('Undo'))).style.color!;
    expect(words, KeycapColors.light.toastAction);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });
}
