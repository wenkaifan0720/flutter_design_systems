// Faces in a pile overlap, but never over a face's initials: in Stint the
// ring round the first face crossed the next one's first letter, so "MR"
// read "ΛR".
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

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
  setUpAll(loadSora);

  for (final direction in TextDirection.values) {
    testWidgets(
      'a group keeps every face\'s initials whole (${direction.name})',
      (tester) async {
        await pumpHost(
          tester,
          const HologramAvatarGroup(
            size: 36,
            overlap: 9,
            max: 3,
            children: [
              HologramAvatar(initials: 'SO', size: 36),
              HologramAvatar(initials: 'MR', size: 36),
              HologramAvatar(initials: 'WM', size: 36),
              HologramAvatar(initials: 'NH', size: 36),
            ],
          ),
          direction: direction,
        );
        const letters = ['SO', 'MR', 'WM', '+1'];
        final ltr = direction == TextDirection.ltr;
        for (var i = 0; i < letters.length - 1; i++) {
          // The first on top: the ring cut round face i, two out, covers the
          // start of face i + 1.
          final cover = _box(tester, letters[i]).inflate(2);
          final next = tester.getRect(find.text(letters[i + 1]));
          expect(
            ltr ? next.left - cover.right : cover.left - next.right,
            greaterThanOrEqualTo(0),
            reason: '${letters[i + 1]} clears the ring over it',
          );
        }
      },
    );
  }
}
