// Fluent 2's push in an app on Fluent2App, as the example is: every platform plays Fluent 2's own page change, never
// Cupertino's slide, and on iOS ui_core's swipe back stands round it, so a swipe from the screen's leading edge still
// pops the page. An app on another app widget gives its routes a Fluent2PageRoute for the same push.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

// The Cupertino push, Flutter's own or cupertino_ui's.
final _cupertinoPush = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == 'CupertinoPageTransition',
);

// An app on Fluent2App, with a page that pushes a Fluent2PageRoute.
Widget _app() => Fluent2App(
  home: Builder(
    builder: (context) => Center(
      child: GestureDetector(
        onTap: () => Navigator.of(context)
            .push(Fluent2PageRoute<void>(builder: (_) => const Text('Second'))),
        child: const Text('Open'),
      ),
    ),
  ),
);

void main() {
  testWidgets("Fluent2App's push is Fluent 2's on every platform", (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_cupertinoPush, findsNothing);
    expect(
      find.ancestor(
        of: find.text('Second'),
        matching: find.byType(Fluent2PageTransition),
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
  }, variant: TargetPlatformVariant.all());

  // iOS's swipe back from the screen's leading edge lives in Cupertino's page
  // transition, which Fluent 2's push replaces; the push keeps it round itself.
  group("iOS's swipe back", () {
    // A drag from the screen's left edge, [by] to the right, slow enough not
    // to be a fling, the finger still down at the end.
    Future<TestGesture> drag(WidgetTester tester, double by) async {
      final gesture = await tester.startGesture(const Offset(4, 300));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(Offset(by / 10, 0));
        await tester.pump(const Duration(milliseconds: 100));
      }
      return gesture;
    }

    Future<Rect> open(WidgetTester tester) async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      return tester.getRect(find.text('Second'));
    }

    testWidgets(
      'a swipe from the left edge past half way pops the page, the one under '
      'it showing as it goes',
      (tester) async {
        await tester.pumpWidget(_app());
        final width =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        for (var time = 0; time < 2; time++) {
          final rest = await open(tester);
          final gesture = await drag(tester, width * .6);
          expect(find.text('Open'), findsOneWidget, reason: 'shown under');
          expect(
            tester.getRect(find.text('Second')).left - rest.left,
            moreOrLessEquals(width * .6, epsilon: 1),
            reason: 'the page follows the finger',
          );
          await gesture.up();
          await tester.pumpAndSettle();
          expect(find.text('Second'), findsNothing, reason: 'popped');
          expect(find.text('Open'), findsOneWidget);
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('a swipe let go short of half way settles the page back', (
      tester,
    ) async {
      await tester.pumpWidget(_app());
      final rest = await open(tester);
      final gesture = await drag(tester, 100);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);
      expect(tester.getRect(find.text('Second')), rest);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });
}
