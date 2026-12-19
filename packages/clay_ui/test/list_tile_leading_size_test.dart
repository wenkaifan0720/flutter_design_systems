// A row's leading slot takes the width it is given: a thumbnail at 48
// stands whole, the words start after it, and the group's dividers with
// them.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a 48 thumbnail stands whole, the words after it', (
    tester,
  ) async {
    const thumb = Key('thumb');
    await tester.pumpWidget(
      ClayApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: ClayGroup(
              children: [
                ClayListTile(
                  leading: const SizedBox.square(key: thumb, dimension: 48),
                  leadingSize: 48,
                  title: const Text('courtyard-door.png'),
                  onTap: () {},
                ),
                ClayListTile(
                  leading: const SizedBox.square(dimension: 48),
                  leadingSize: 48,
                  title: const Text('stair-landing.heic'),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byKey(thumb));
    expect(box.size, const Size(48, 48));
    final words = tester.getRect(find.text('courtyard-door.png'));
    expect(words.left - box.right, ClaySpacing.medium);
    final row = tester.getRect(find.byType(ClayListTile).first);
    expect(box.left - row.left, ClayListTile.inset);
  });

  testWidgets('a glyph keeps its 36 slot by default', (tester) async {
    const glyph = Key('glyph');
    await tester.pumpWidget(
      const ClayApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: ClayListTile(
              leading: SizedBox.square(key: glyph, dimension: 20),
              title: Text('Reminders'),
            ),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byKey(glyph));
    final words = tester.getRect(find.text('Reminders'));
    final row = tester.getRect(find.byType(ClayListTile));
    expect(words.left - row.left, ClayListTile.leadingExtent);
    expect(box.center.dx - row.left, ClayListTile.inset + 18);
  });
}
