// Ledger's glyphs are widgets (usually an Icon): a part draws an app's
// widget at its own glyph size in its own ink through IconTheme, and an Icon
// of a left or right chevron or arrow still turns in a right-to-left page,
// as Ledger's own glyphs do.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> _pump(WidgetTester tester, TextDirection dir, Widget child) =>
    tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Directionality(
          textDirection: dir,
          child: LedgerScreen(body: Center(child: child)),
        ),
      ),
    );

void main() {
  for (final dir in TextDirection.values) {
    testWidgets(
      'an app\'s Icon(chevronRight) points to the reading end (${dir.name})',
      (tester) async {
        await _pump(
          tester,
          dir,
          Column(
            children: [
              LedgerButton(
                const Text('Continue'),
                icon: const Icon(LucideIcons.arrowRight),
                iconAfter: true,
                onPressed: () {},
              ),
              LedgerIconButton(
                const Icon(LucideIcons.chevronRight),
                semanticLabel: 'Next',
                onPressed: () {},
              ),
            ],
          ),
        );
        final rtl = dir == TextDirection.rtl;
        expect(
          find.byIcon(rtl ? LucideIcons.arrowLeft : LucideIcons.arrowRight),
          findsOneWidget,
        );
        expect(
          find.byIcon(rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight),
          findsOneWidget,
        );
        expect(
          find.byIcon(rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft),
          findsNothing,
        );
      },
    );
  }

  testWidgets("any widget takes the part's glyph size and ink", (tester) async {
    IconThemeData? seen;
    await _pump(
      tester,
      TextDirection.ltr,
      LedgerButton.filled(
        const Text('Save'),
        icon: Builder(
          builder: (context) {
            seen = IconTheme.of(context);
            return const SizedBox.square(dimension: 16);
          },
        ),
        onPressed: () {},
      ),
    );
    final words = tester.widget<RichText>(
      find.descendant(
        of: find.byType(LedgerButton),
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == 'Save',
        ),
      ),
    );
    expect(seen?.size, greaterThan(0));
    expect(seen?.color, words.text.style?.color);
  });
}
