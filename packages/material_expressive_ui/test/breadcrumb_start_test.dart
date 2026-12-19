// A trail that fits stands at the start of its space; one too wide scrolls
// from its end, the current page in view.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

Future<void> _pump(WidgetTester tester, TextDirection direction) async {
  tester.view
    ..physicalSize = const Size(900, 200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ExpressiveApp(
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            key: const ValueKey('space'),
            width: 700,
            child: ExpressiveBreadcrumb(
              items: [
                ExpressiveBreadcrumbItem(const Text('Tasks'), onPressed: () {}),
                const ExpressiveBreadcrumbItem(Text('Proof')),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a trail that fits stands at its start', (tester) async {
    await _pump(tester, TextDirection.ltr);
    final space = tester.getRect(find.byKey(const ValueKey('space')));
    final first = tester.getRect(find.byType(ExpressiveTextButton));
    expect(first.left, space.left);
  });

  testWidgets('at its start right to left', (tester) async {
    await _pump(tester, TextDirection.rtl);
    final space = tester.getRect(find.byKey(const ValueKey('space')));
    final first = tester.getRect(find.byType(ExpressiveTextButton));
    expect(first.right, space.right);
  });
}
