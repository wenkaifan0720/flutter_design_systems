// The side of a layout on a phone held sideways: it keeps clear of the notch, and its
// places scroll.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Finder icon(int i) => find.byWidgetPredicate(
    (widget) => widget is AntIcon && widget.key == ValueKey(i),
  );
  for (final scale in [1.0, 2.0]) {
    testWidgets('the side stands beside the notch and its places scroll, text '
        '${scale.round()}x', (tester) async {
      const notch = FakeViewPadding(left: 62, right: 62, bottom: 21);
      tester.view
        ..physicalSize = const Size(874, 402)
        ..devicePixelRatio = 1
        ..padding = notch
        ..viewPadding = notch;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      late EdgeInsets page;
      var open = 0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => AntApp(
            home: AntLayout.branches(
              items: [
                for (var i = 0; i < 12; i++)
                  AntTabBarItem(
                    icon: AntIcon(AntIcons.homeOutlined, key: ValueKey(i)),
                    label: 'Place $i',
                  ),
              ],
              selectedIndex: open,
              onChanged: (i) => setState(() => open = i),
              branches: [
                for (var i = 0; i < 12; i++)
                  (context) {
                    page = MediaQuery.paddingOf(context);
                    return const SizedBox.expand();
                  },
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(page.left, 0);
      expect(page.right, 62);
      final side = tester.getRect(find.byType(AntSider));
      expect((side.left, side.width), (0, 80 + 62));
      final first = tester.getRect(icon(0));
      expect(first.left, greaterThanOrEqualTo(62));

      final last = icon(11);
      expect(tester.getRect(last).bottom, greaterThan(402));
      await tester.drag(icon(3), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.getRect(last).bottom, lessThanOrEqualTo(402));
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(open, 11);
    });
  }
}
