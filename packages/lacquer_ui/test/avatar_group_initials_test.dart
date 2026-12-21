// Faces in a pile overlap, but never over a face's initials: in Stint's
// project rows the next ring hid the second letter.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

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
        await pumpLacquer(
          tester,
          const Align(
            alignment: AlignmentDirectional.topStart,
            child: LacquerAvatarGroup(
              max: 3,
              avatars: [
                LacquerAvatar(name: 'Nia Hall'),
                LacquerAvatar(name: 'Ines Park'),
                LacquerAvatar(name: 'Mira Rao'),
                LacquerAvatar(name: 'Sam Okafor'),
              ],
            ),
          ),
          direction: direction,
        );
        const letters = ['NH', 'IP', 'MR', '+1'];
        final ltr = direction == TextDirection.ltr;
        final group = tester.getRect(find.byType(LacquerAvatarGroup));
        for (var i = 0; i < letters.length; i++) {
          // Each face stands whole inside the group.
          final box = _box(tester, letters[i]);
          expect(box.left, greaterThanOrEqualTo(group.left - 0.01));
          expect(box.right, lessThanOrEqualTo(group.right + 0.01));
          if (i == letters.length - 1) continue;
          // Each on top of the one before: face i + 1's ring covers the
          // end of face i.
          final words = tester.getRect(find.text(letters[i]));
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
