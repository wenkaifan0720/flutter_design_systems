// A dialog's content is words or parts (radios, a button, a form). Words are
// set on the device grid as every Pixel label is; parts keep the size they
// have anywhere else, their own labels with them.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

Widget _parts() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    PixelRadio<int>(
      value: 0,
      groupValue: 0,
      label: const Text('Light'),
      onChanged: (_) {},
    ),
    PixelButton.primary(onPressed: () {}, child: const Text('Apply')),
  ],
);

void main() {
  for (final dpr in [1.0, 2.0, 3.0]) {
    testWidgets('parts in a dialog are the size they are outside it at $dpr', (
      tester,
    ) async {
      setView(tester, dpr, const Size(800, 800));
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 300, child: _parts()),
              SizedBox(
                width: 340,
                child: PixelDialog(
                  title: const Text('Theme'),
                  content: _parts(),
                ),
              ),
            ],
          ),
        ),
      );
      for (final words in ['Light', 'Apply']) {
        final [outside, inside] = [
          for (final e in find.text(words).evaluate())
            tester.getRect(find.byElementPredicate((x) => x == e)),
        ];
        expect(inside.height, moreOrLessEquals(outside.height), reason: words);
        expect(inside.width, moreOrLessEquals(outside.width), reason: words);
      }
      final [outside, inside] = [
        for (final e in find.byType(PixelButton).evaluate())
          tester.getRect(find.byElementPredicate((x) => x == e)),
      ];
      expect(inside.height, moreOrLessEquals(outside.height));
    });
  }

  testWidgets('words in a dialog are set on the device grid', (tester) async {
    setView(tester, 2);
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 340,
          child: PixelDialog(
            title: Text('Delete book?'),
            content: Text('Its notes go with it.'),
          ),
        ),
      ),
    );
    for (final words in ['Delete book?', 'Its notes go with it.']) {
      expect(
        find.ancestor(
          of: find.text(words),
          matching: find.byType(PixelDeviceBox),
        ),
        findsOneWidget,
        reason: words,
      );
    }
  });
}
