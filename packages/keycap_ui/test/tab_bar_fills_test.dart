// On a phone a tab bar reaches from edge to edge, also where one of its words is
// too long for an equal share. It stopped short of the edge then.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

void main() {
  setUpAll(keycapLoadFonts);

  for (final tray in [true, false]) {
    for (final direction in TextDirection.values) {
      testWidgets('a tab bar is as wide as its room, '
          '${tray ? 'in a tray' : 'without one'}, ${direction.name}', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(360, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const names = ['To do', 'In work', 'Waiting for you', 'Done'];
        await tester.pumpWidget(
          KeycapApp(
            home: Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 344,
                  child: KeycapTabBar<int>(
                    tray: tray,
                    style: KeycapButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    tabs: [
                      for (final (i, name) in names.indexed)
                        KeycapSegment(value: i, label: Text(name)),
                    ],
                    value: 0,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final keys = [
          for (final name in names)
            tester.getRect(
              find.ancestor(
                of: find.text(name),
                matching: find.byType(AnimatedKeycapCap),
              ),
            ),
        ];
        final row = keys.reduce((a, b) => a.expandToInclude(b));
        // The tray is a little wider than its keys.
        expect(row.left, closeTo(8, 4));
        expect(row.right, closeTo(352, 4));
        for (final (i, name) in names.indexed) {
          final words = tester.getRect(find.text(name));
          expect(words.width, lessThan(keys[i].width));
          expect(words.center.dx, closeTo(keys[i].center.dx, 1));
        }
      });
    }
  }
}
