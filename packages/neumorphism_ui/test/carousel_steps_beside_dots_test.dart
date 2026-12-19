// stepsBesideDots stands the step back and on either side of the dots, at a
// narrow width too, where the strip otherwise has none.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

Future<void> _pump(WidgetTester tester, {required bool beside}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(800, 600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    NeumorphicApp(
      home: Center(
        child: SizedBox(
          width: 420,
          child: NeumorphicCarouselView(
            semanticLabel: 'Files',
            height: 160,
            stepsBesideDots: beside,
            children: const [Text('One'), Text('Two'), Text('Three')],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a narrow strip has no steps by default', (tester) async {
    await _pump(tester, beside: false);
    expect(find.byType(NeumorphicIconButton), findsNothing);
  });

  testWidgets('the steps stand either side of the dots', (tester) async {
    await _pump(tester, beside: true);
    final keys = find.byType(NeumorphicIconButton);
    expect(keys, findsNWidgets(2));
    final dots = tester.getRect(find.byType(NeumorphicPageDots));
    final back = tester.getRect(keys.first), on = tester.getRect(keys.last);
    expect(back.right, lessThanOrEqualTo(dots.left));
    expect(on.left, greaterThanOrEqualTo(dots.right));
    expect(back.center.dy, closeTo(dots.center.dy, 1));
    expect(on.center.dy, closeTo(dots.center.dy, 1));
    // Under the strip, which keeps the whole width.
    expect(back.top, greaterThan(tester.getRect(find.text('One')).bottom));
    await tester.tap(keys.last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<NeumorphicPageDots>(find.byType(NeumorphicPageDots))
          .selectedIndex,
      1,
    );
  });
}
