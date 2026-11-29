// Lacquer's push on an app built on Flutter's own MaterialApp, as most apps
// that take Lacquer are (and its example, Folio). Lacquer's library is on
// material_ui, so the PageTransitionsTheme its theme lays is material_ui's:
// Flutter's MaterialPageRoute never reads it, and on a Mac plays the
// Cupertino slide. So the app puts lacquerPageTransitions, a map of
// widgets-level builders, in its own ThemeData.
//
// ui_core's example/test/page_transitions_test.dart, with Lacquer's map in
// place of its stand-in. The push is Lacquer's on every platform: the page
// stands where it will stay from its first frames and the light crosses it,
// not the page; on iOS the map keeps iOS's swipe back from the screen's
// leading edge round it.
import 'package:lacquer_ui/lacquer_ui.dart' show lacquerPageTransitions;
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransition;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// An app on Flutter's MaterialApp, its ThemeData carrying [transitions], with
// a page that pushes a MaterialPageRoute.
Widget _app({Map<TargetPlatform, PageTransitionsBuilder>? transitions}) =>
    MaterialApp(
      theme: ThemeData(
        pageTransitionsTheme: transitions == null
            ? const PageTransitionsTheme()
            : PageTransitionsTheme(builders: transitions),
      ),
      home: Builder(
        builder: (context) => Center(
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ColoredBox(
                  color: Color(0xFFFFFFFF),
                  child: Center(child: Text('Second')),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );

void main() {
  testWidgets(
    "Lacquer's map in the app's ThemeData is the push a MaterialPageRoute "
    'plays',
    (tester) async {
      await tester.pumpWidget(_app(transitions: lacquerPageTransitions));
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final mid = tester.getRect(find.text('Second'));
      // Not Flutter's Cupertino slide, the one a Mac's MaterialPageRoute
      // plays without the map; on iOS too, where the map keeps only iOS's
      // swipe back round Lacquer's push.
      expect(find.byType(CupertinoPageTransition), findsNothing);
      await tester.pumpAndSettle();
      final rest = tester.getRect(find.text('Second'));
      // Lacquer's: the page in place from its first frames (the light moves,
      // not the page), so nothing at its end is clipped on the way.
      expect(mid, rest);
    },
    variant: TargetPlatformVariant.all(),
  );

  testWidgets(
    "without it, a Mac's MaterialPageRoute plays the Cupertino slide",
    (tester) async {
      await tester.pumpWidget(_app());
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(CupertinoPageTransition), findsWidgets);
      await tester.pumpAndSettle();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  // iOS's swipe back from the screen's leading edge lives in Cupertino's page
  // transition, which Lacquer's push replaces; the map's iOS entry keeps it
  // round the push (ui_core's SwipeBackPageTransitionsBuilder).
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
      'a swipe from the left edge past half way pops the page, the one '
      'under it showing as it goes',
      (tester) async {
        await tester.pumpWidget(_app(transitions: lacquerPageTransitions));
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
      await tester.pumpWidget(_app(transitions: lacquerPageTransitions));
      final rest = await open(tester);
      final gesture = await drag(tester, 100);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);
      expect(tester.getRect(find.text('Second')), rest);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });
}
