// The ink act out of use reads off: faint glass, its word in the text colour
// at half strength, at least 3:1 on the page, against the white word of the
// one in use; in light and dark.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

Color _word(WidgetTester tester) => tester
    .widget<RichText>(
      find.descendant(
        of: find.byType(FrostedButton),
        matching: find.byType(RichText),
      ),
    )
    .text
    .style!
    .color!;

void main() {
  for (final b in Brightness.values) {
    testWidgets('the ink act out of use reads off, ${b.name}', (tester) async {
      final theme = FrostedThemeData.opal(b);
      Future<void> pump(VoidCallback? onPressed) => tester.pumpWidget(
        FrostedApp(
          theme: theme,
          home: Center(
            child: FrostedButton(
              onPressed: onPressed,
              child: const Text('Save changes'),
            ),
          ),
        ),
      );
      await pump(() {});
      await tester.pumpAndSettle();
      final live = _word(tester);
      await pump(null);
      await tester.pumpAndSettle();
      final off = _word(tester);
      final s = theme.colorScheme;
      expect(off, isNot(live));
      expect(off.a, closeTo(s.textPrimary.a * .5, 0.01));
      expect(
        RawPalette.contrastRatio(off, s.background),
        greaterThanOrEqualTo(3),
      );
      // Well under the page's own words, so it reads as off.
      expect(
        RawPalette.contrastRatio(off, s.background),
        lessThan(RawPalette.contrastRatio(s.textSecondary, s.background) * .7),
      );
    });
  }
}
