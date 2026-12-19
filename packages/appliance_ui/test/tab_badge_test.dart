// A tab's badge stands beside its words, not on the bar's corner, and a
// hugging bar makes room for it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _bar({bool? expand}) => ApplianceApp(
  home: Center(
    child: ApplianceTabBar<int>(
      value: 0,
      expand: expand,
      onChanged: (_) {},
      tabs: const [
        ApplianceSegment(value: 0, label: Text('Details')),
        ApplianceSegment(
          value: 1,
          label: Text('Comments'),
          badge: ApplianceBadge(Text('12')),
          semanticLabel: 'Comments, 12 unread',
        ),
      ],
    ),
  ),
);

void main() {
  for (final expand in [true, false]) {
    testWidgets(
      'the badge follows its words, ${expand ? 'spanning' : 'hugging'}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(800, 400);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_bar(expand: expand));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final words = tester.getRect(find.text('Comments'));
        final badge = tester.getRect(find.byType(ApplianceBadge));
        expect(badge.left - words.right, inInclusiveRange(4, 12));
        expect((badge.center.dy - words.center.dy).abs(), lessThan(3));
        final tab = tester.getRect(find.byType(ApplianceTabBar<int>));
        expect(badge.right, lessThan(tab.right));
      },
    );
  }
}
