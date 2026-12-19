// A picture and a document each have a glyph of their own, apart from a
// bare file's, on the icons' 12 by 12 grid.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  test('image and document stand apart from file', () {
    for (final icon in [PixelIcons.image, PixelIcons.document]) {
      expect(PixelIcons.all[icon.name], same(icon));
      expect((icon.width, icon.height), (12, 12));
      expect(icon.rows, isNot(PixelIcons.file.rows));
    }
    expect(PixelIcons.image.rows, isNot(PixelIcons.document.rows));
  });

  testWidgets('both draw', (tester) async {
    await tester.pumpWidget(
      const PixelApp(
        home: Row(
          children: [
            PixelIcon(PixelIcons.image),
            PixelIcon(PixelIcons.document),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(PixelIcon), findsNWidgets(2));
  });
}
