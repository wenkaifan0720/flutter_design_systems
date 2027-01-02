// How large a picture is, and where it is the other way round.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:windows_95_ui/windows_95_ui.dart';

import 'app.dart';

const _flag = Win95PictureData(['nww', 'n..'], matchTextDirection: true);

void main() {
  useWholePixels();
  const folder = Win95Picture(Win95Pictures.folder);

  test('each of the pictures has 32 rows of 32 pixels', () {
    for (final picture in [
      Win95Pictures.folder,
      Win95Pictures.file,
      Win95Pictures.inbox,
    ]) {
      expect({for (final row in picture.rows) row.length}, {32});
      expect(picture.rows, hasLength(32));
    }
  });

  testWidgets(
    'a page with nothing in it shows its picture twice as large with a '
    'finger',
    (tester) async {
      await tester.pumpWidget(
        page(
          const Win95StatusView(picture: folder, title: Text('No tasks yet')),
        ),
      );
      final side = defaultTargetPlatform == TargetPlatform.windows
          ? 32.0
          : 64.0;
      expect(tester.getSize(find.byType(Win95Picture)), Size.square(side));
    },
    variant: both,
  );

  testWidgets('the picture of a message grows with the words', (tester) async {
    for (final (scale, side) in [(1.0, 32.0), (2.0, 64.0)]) {
      await tester.pumpWidget(
        app(
          textScale: scale,
          Win95MessageBox(
            title: const Text('Notes'),
            icon: folder,
            message: const Text('The folder is full.'),
            actions: [Win95Button(onPressed: () {}, child: const Text('OK'))],
          ),
        ),
      );
      expect(tester.getSize(find.byType(Win95Picture)), Size.square(side));
      expect(
        tester.renderObject(
          find.descendant(
            of: find.byType(Win95Picture),
            matching: find.byType(Win95Paint),
          ),
        ),
        paints..rect(
          rect: Offset(3 * scale, 5 * scale) & Size(11 * scale, scale),
          color: const Color(0xFF806000),
        ),
      );
    }
  }, variant: desktop);

  testWidgets('one that points somewhere follows the text', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          Directionality(
            textDirection: direction,
            child: const Win95Picture(_flag, semanticLabel: 'A flag'),
          ),
        ),
      );
      expect(
        tester.renderObject(find.byType(Win95Paint)),
        paints..rect(
          rect: Rect.fromLTWH(direction == TextDirection.ltr ? 0 : 2, 0, 1, 1),
          color: const Color(0xFF000080),
        ),
      );
      expect(find.bySemanticsLabel('A flag'), findsOneWidget);
    }
  });
}
