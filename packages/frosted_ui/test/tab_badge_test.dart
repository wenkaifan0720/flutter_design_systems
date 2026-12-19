// A tab's badge stands beside its name, inside the tab, not on the bar's
// outer corner; and the tab is as wide chosen or not, so choosing one moves
// nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

Widget _bar(int chosen) => FrostedApp(
  home: Center(
    child: SizedBox(
      width: 358,
      child: FrostedTabBar(
        tabs: const [Text('Details'), Text('Comments')],
        badges: const {1: FrostedBadge(2, label: '2 unread')},
        selectedIndex: chosen,
        expand: true,
        onChanged: (_) {},
      ),
    ),
  ),
);

void main() {
  testWidgets('the badge stands beside the name, inside its tab', (
    tester,
  ) async {
    await tester.pumpWidget(_bar(0));
    await tester.pumpAndSettle();
    final name = tester.getRect(find.text('Comments'));
    final badge = tester.getRect(find.byType(FrostedBadge));
    expect(badge.left - name.right, inInclusiveRange(4, 10));
    expect((badge.center.dy - name.center.dy).abs(), lessThan(2));
    final bar = tester.getRect(find.byType(FrostedTabBar));
    expect(badge.right, lessThan(bar.right - 8));
  });

  testWidgets('a screen reader hears the badge with its tab', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_bar(0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('2 unread')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the badged tab is as wide chosen or not', (tester) async {
    await tester.pumpWidget(_bar(0));
    await tester.pumpAndSettle();
    final unchosen = tester.getRect(find.byType(FrostedBadge));
    await tester.pumpWidget(_bar(1));
    await tester.pumpAndSettle();
    final chosen = tester.getRect(find.byType(FrostedBadge));
    expect(chosen.left, closeTo(unchosen.left, 0.5));
  });
}
