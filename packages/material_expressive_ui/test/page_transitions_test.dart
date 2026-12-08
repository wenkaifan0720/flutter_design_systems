// Material Expressive's push on an app's own MaterialApp, Flutter's or
// material_ui's (an app on ExpressiveApp has the look's push already). Neither
// reads the theme the look's host builds, so the look exposes its
// transitions as a map of widgets-level PageTransitionsBuilders,
// expressivePageTransitions, one map for both Materials, and the app puts it
// in its own ThemeData. Without it, a Mac plays the Cupertino slide.
//
// ui_core's example/test/page_transitions_test.dart, with the look's map in
// place of its stand-in. The map's push: the look's fade-forwards (96dp of
// travel and a fade) on every platform but iOS, with Android's predictive
// back on Android; the Cupertino slide on iOS, with ui_core's edge
// swipe-back.
import 'package:cupertino_ui/cupertino_ui.dart'
    as cupertino
    show CupertinoPageTransition;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/src/material_expressive/internal/flutter/cupertino_page_transition.dart'
    show CupertinoPageTransition;

// Fade-forwards' travel, in logical pixels.
const double _fadeForwardsTravel = 96;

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
              MaterialPageRoute<void>(builder: (_) => const Text('Second')),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );

// How far the pushed page stands from where it comes to rest, 50 ms into the
// push (the travel still ahead of it), and whether the Cupertino slide, the
// default on a Mac, carries it then.
Future<({double ahead, bool slide})> _push(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  final moving = tester.getTopLeft(find.text('Second')).dx;
  // The look's copy of the slide, or Flutter's own (a MaterialApp's default).
  final slide =
      find.byType(CupertinoPageTransition).evaluate().isNotEmpty ||
      find.byType(cupertino.CupertinoPageTransition).evaluate().isNotEmpty;
  await tester.pumpAndSettle();
  expect(find.text('Second'), findsOneWidget);
  return (
    ahead: moving - tester.getTopLeft(find.text('Second')).dx,
    slide: slide,
  );
}

// The window's width, in logical pixels.
double _window(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio;

void main() {
  testWidgets(
    "the look's map in the app's ThemeData is the push a MaterialPageRoute "
    'plays',
    (tester) async {
      final window = _window(tester);
      await tester.pumpWidget(_app(transitions: expressivePageTransitions));
      final (:ahead, :slide) = await _push(tester);
      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS:
          // The Cupertino slide, across the window.
          expect(slide, isTrue);
          expect(ahead, greaterThan(window / 2));
        case _:
          // The look's fade-forwards: 96dp at most, never across the window.
          expect(slide, isFalse);
          expect(ahead, greaterThan(0));
          expect(ahead, lessThanOrEqualTo(_fadeForwardsTravel));
      }
    },
    variant: TargetPlatformVariant.all(),
  );

  testWidgets("iOS: with the look's map, the edge swipe still pops the page", (
    tester,
  ) async {
    await tester.pumpWidget(_app(transitions: expressivePageTransitions));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final window = _window(tester);
    final gesture = await tester.startGesture(const Offset(4, 300));
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.moveBy(Offset(window * 0.6, 0));
    await tester.pump();
    // The page follows the finger.
    expect(tester.getTopLeft(find.text('Second')).dx, greaterThan(window / 2));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    "without it, a Mac's MaterialPageRoute plays the Cupertino slide",
    (tester) async {
      await tester.pumpWidget(_app());
      final (:ahead, :slide) = await _push(tester);
      expect(slide, isTrue);
      expect(ahead, greaterThan(_window(tester) / 2));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
