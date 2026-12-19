// A tag can take a glyph in place of its tone's pip: a hash before an ID,
// where the neutral dash would read as a minus.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() {
  testWidgets('the glyph stands before the words, in the pip colour', (
    tester,
  ) async {
    const hash = IconData(0x23);
    await tester.pumpWidget(
      const SketchApp(
        home: Center(
          child: SketchTag(label: Text('ST-101'), icon: Icon(hash)),
        ),
      ),
    );
    final glyph = tester.getRect(find.byIcon(hash));
    final words = tester.getRect(find.text('ST-101'));
    expect(glyph.right, lessThanOrEqualTo(words.left));
    expect(glyph.width, 12);
    final theme = SketchTheme.of(tester.element(find.byType(SketchTag)));
    final icon = IconTheme.of(tester.element(find.byIcon(hash)));
    expect(icon.color, theme.colors.textMuted);
    // The glyph says nothing of its own: the tag is named by its words.
    expect(find.bySemanticsLabel('ST-101'), findsOne);
  });
}
