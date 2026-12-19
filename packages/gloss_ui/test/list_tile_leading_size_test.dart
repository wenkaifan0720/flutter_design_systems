// A row's leading square holds a thumbnail at the size asked (24 by
// default, a glyph's), the title starts after it, and a well of such rows
// starts its rules where their titles do.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

Widget _row(double? size) => GlossApp(
  home: Center(
    child: SizedBox(
      width: 360,
      child: GlossWell(
        children: [
          for (final name in ['a.png', 'b.png'])
            size == null
                ? GlossListTile(
                    leading: SizedBox.expand(key: ValueKey(name)),
                    title: Text(name),
                  )
                : GlossListTile(
                    leadingSize: size,
                    leading: SizedBox.expand(key: ValueKey(name)),
                    title: Text(name),
                  ),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets('a glyph square by default', (tester) async {
    await tester.pumpWidget(_row(null));
    expect(
      tester.getSize(find.byKey(const ValueKey('a.png'))),
      const Size(24, 24),
    );
  });

  testWidgets('a thumbnail square when asked, the title after it', (
    tester,
  ) async {
    await tester.pumpWidget(_row(48));
    final thumb = tester.getRect(find.byKey(const ValueKey('a.png')));
    expect(thumb.size, const Size(48, 48));
    final title = tester.getRect(find.text('a.png'));
    expect(title.left - thumb.right, GlossSpacing.medium);
  });
}
