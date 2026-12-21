// Faces in a pile overlap, but never over a face's initials: in Stint's
// project rows the next ring hid the second letter (NI, IF, Mi).
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

// The box each face stands in, under the group's stack.
Rect _box(WidgetTester tester, String letters) => tester.getRect(
  find
      .ancestor(
        of: find.text(letters),
        matching: find.byType(PositionedDirectional),
      )
      .first,
);

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'a group keeps every face\'s initials whole (${direction.name})',
      (tester) async {
        await pumpSketch(
          tester,
          Directionality(
            textDirection: direction,
            child: const Align(
              alignment: AlignmentDirectional.topStart,
              child: SketchAvatarGroup(
                max: 3,
                avatars: [
                  SketchAvatar(name: 'Nia Hall'),
                  SketchAvatar(name: 'Ines Fox'),
                  SketchAvatar(name: 'Mira Rao'),
                  SketchAvatar(name: 'Sam Okafor'),
                ],
              ),
            ),
          ),
        );
        const letters = ['NH', 'IF', 'MR', '+1'];
        final ltr = direction == TextDirection.ltr;
        for (var i = 0; i < letters.length - 1; i++) {
          final words = tester.getRect(find.text(letters[i]));
          // Each on top of the one before: face i + 1's ring covers face i's end.
          final cover = _box(tester, letters[i + 1]);
          expect(
            ltr ? cover.left - words.right : words.left - cover.right,
            greaterThanOrEqualTo(0),
            reason: '${letters[i]} clears the ring over it',
          );
        }
      },
    );
  }
}
