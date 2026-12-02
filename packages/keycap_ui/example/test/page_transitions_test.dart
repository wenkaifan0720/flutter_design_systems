// Keycap's push in an app on KeycapApp, as the example is: every platform plays Keycap's own page change, never
// Cupertino's slide, and on iOS ui_core's swipe back stands round it, so a swipe from the screen's leading edge still
// pops the page. An app on another app widget gives its routes a KeycapPageRoute for the same push.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

// The Cupertino push, Flutter's own or cupertino_ui's.
final _cupertinoPush = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == 'CupertinoPageTransition',
);

// An app on KeycapApp, with a page that pushes a KeycapPageRoute.
Widget _app() => KeycapApp(
  home: Builder(
    builder: (context) => Center(
      child: GestureDetector(
        onTap: () => Navigator.of(context)
            .push(KeycapPageRoute<void>(builder: (_) => const Text('Second'))),
        child: const Text('Open'),
      ),
    ),
  ),
);

void main() {
  testWidgets("KeycapApp's push is Keycap's on every platform", (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final mid = tester.getRect(find.text('Second'));
    expect(_cupertinoPush, findsNothing);
    await tester.pumpAndSettle();
    final rest = tester.getRect(find.text('Second'));
    // Keycap's: in from the end side, a short way, never across.
    expect(mid.top, rest.top);
    expect(
      mid.left - rest.left,
      inInclusiveRange(1, KeycapPageTransitionsBuilder.travel),
    );
  }, variant: TargetPlatformVariant.all());

  // iOS's swipe back from the screen's leading edge lives in Cupertino's page
  // transition, which Keycap's push replaces; the push keeps it round itself.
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
