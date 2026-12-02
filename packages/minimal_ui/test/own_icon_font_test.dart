// An app's own icon font (not Lucide) draws as given in Minimal's parts: the same glyph, at the part's size and in
// its ink, never re-cut or dropped. Only Lucide's glyphs are re-cut onto the cut nearest the theme's stroke
// (MinimalIcon.stroked): the reason the parts take an IconData, not a Widget.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _own = IconData(0xe901, fontFamily: 'AppGlyphs');

void main() {
  testWidgets('an own-font glyph draws as given in a button, a list row and '
      'a chip', (tester) async {
    await tester.pumpWidget(
      MinimalApp(
        home: Column(
          children: [
            MinimalButton(
              icon: const Icon(_own),
              onPressed: () {},
              child: const Text('Save'),
            ),
            const MinimalListTile(title: Text('Inbox'), icon: Icon(_own)),
            MinimalChip(
              const Text('Starred'),
              icon: const Icon(_own),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final drawn = tester
        .widgetList<Icon>(find.byType(Icon))
        .where((icon) => icon.icon == _own)
        .toList();
    expect(drawn, hasLength(3));
    final theme = MinimalThemeData.standard();
    for (final icon in drawn) {
      expect(icon.size, greaterThan(0));
      expect(icon.color, isNotNull);
    }
    // The list row's glyph is in the row's quiet ink, as a Lucide one is.
    expect(drawn[1].color, theme.colors.mutedForeground);
  });

  test('only a Lucide glyph is re-cut at the theme stroke', () {
    expect(MinimalIcon.stroked(_own, 1.5), same(_own));
    expect(MinimalIcon.stroked(_own, 2), same(_own));
    expect(MinimalIcon.stroked(LucideIcons.bell, 1.5).fontFamily, 'Lucide300');
    expect(MinimalIcon.stroked(LucideIcons.bell, 2), same(LucideIcons.bell));
  });
}
