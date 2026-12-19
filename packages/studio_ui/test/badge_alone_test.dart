// A badge with nothing under it stands alone, whole: beside a tab's words
// it is not clipped to a narrow child.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  testWidgets('a badge alone is its whole tile', (tester) async {
    await tester.pumpWidget(
      const StudioApp(
        home: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Comments'),
              SizedBox(width: 6),
              StudioBadge(count: 2),
            ],
          ),
        ),
      ),
    );
    final badge = tester.getRect(find.byType(StudioBadge));
    final tile = tester.getRect(
      find.descendant(
        of: find.byType(StudioBadge),
        matching: find.byType(Container),
      ),
    );
    // The tile is the badge: nothing of it stands outside, to be clipped.
    expect(badge, tile);
    expect(tile.width, greaterThanOrEqualTo(20));
    expect(tile.height, greaterThanOrEqualTo(18));
    expect(tester.getSemantics(find.byType(StudioBadge)).value, '2');
  });

  testWidgets('a badge on a child still stands at its corner', (tester) async {
    await tester.pumpWidget(
      const StudioApp(
        home: Center(
          child: StudioBadge(count: 3, child: SizedBox.square(dimension: 24)),
        ),
      ),
    );
    final badge = tester.getRect(find.byType(StudioBadge));
    final tile = tester.getRect(
      find.descendant(
        of: find.byType(StudioBadge),
        matching: find.byType(Container),
      ),
    );
    expect(tile.topRight, badge.topRight);
    expect(badge.width, greaterThan(24));
  });
}
