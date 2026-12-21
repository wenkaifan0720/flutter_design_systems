// Portholes in a pile overlap, but never over a face's initials: in
// Stint's project rows the next ring hid the second letter. At large text
// the portholes grow, and the group with them.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';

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
  setUpAll(applianceLoadFonts);

  for (final direction in TextDirection.values) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets(
        'a group keeps every face\'s initials whole (${direction.name}, ${scale}x)',
        (tester) async {
          await tester.pumpWidget(
            ApplianceApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: const Align(
                alignment: AlignmentDirectional.topStart,
                child: ApplianceAvatarGroup(
                  names: [
                    'Nia Hall',
                    'Ines Park',
                    'Mira Rao',
                    'Sam Okafor',
                    'Lena Shaw',
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          const letters = ['NH', 'IP', 'MR', '+2'];
          final ltr = direction == TextDirection.ltr;
          final group = tester.getRect(find.byType(ApplianceAvatarGroup));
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
}
