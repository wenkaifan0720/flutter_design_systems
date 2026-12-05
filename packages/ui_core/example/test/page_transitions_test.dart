// A design system's push on an app built on Flutter's own MaterialApp, as
// most apps that take a design system are. A design system's library is on
// material_ui, so a PageTransitionsTheme it installs in the Material theme
// it builds is material_ui's: Flutter's MaterialPageRoute never reads it,
// and on a Mac plays the Cupertino slide. A design system exposes its
// transitions as
// a map of widgets-level PageTransitionsBuilders instead, one map for both
// Materials, and the app puts it in its own ThemeData.
//
// The example's own pages stay Material-free; this test stands in for a
// design system's example, which copies it with its own map.
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransition;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _pushed = ValueKey<String>('the look pushed this page');

// A design system's push: the page fades in, marked so the test can see
// whose push
// played.
class _LookPush extends PageTransitionsBuilder {
  const _LookPush();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => KeyedSubtree(
    key: route.isFirst ? null : _pushed,
    child: FadeTransition(opacity: animation, child: child),
  );
}

// What a design system's library exposes, beside its theme: one push for
// every
// platform.
final Map<TargetPlatform, PageTransitionsBuilder> _lookPageTransitions = {
  for (final platform in TargetPlatform.values) platform: const _LookPush(),
};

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

void main() {
  testWidgets(
    "the look's map in the app's ThemeData is the push a MaterialPageRoute "
    'plays',
    (tester) async {
      await tester.pumpWidget(_app(transitions: _lookPageTransitions));
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.ancestor(of: find.text('Second'), matching: find.byKey(_pushed)),
        findsOneWidget,
      );
      expect(find.byType(CupertinoPageTransition), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);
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
      expect(find.byKey(_pushed), findsNothing);
      expect(find.byType(CupertinoPageTransition), findsWidgets);
      await tester.pumpAndSettle();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  // iOS's swipe back from the screen's leading edge lives in Cupertino's
  // page transition, which the design system's map replaces; rawSwipeBack
  // puts it back round the design system's push. A design system's example
  // wraps its map in it.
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

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.ancestor(of: find.text('Second'), matching: find.byKey(_pushed)),
        findsOneWidget,
        reason: "the look's push plays",
      );
      expect(find.byType(CupertinoPageTransition), findsNothing);
      await tester.pumpAndSettle();
    }

    testWidgets(
      "with the look's map, a swipe from the left edge past half way pops "
      'the page, the one under it showing as it goes',
      (tester) async {
        await tester.pumpWidget(
          _app(transitions: rawSwipeBack(_lookPageTransitions)),
        );
        final width =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        for (var time = 0; time < 2; time++) {
          await open(tester);
          final gesture = await drag(tester, width * .6);
          expect(find.text('Open'), findsOneWidget, reason: 'shown under');
          expect(
            tester.getTopLeft(find.text('Second')).dx,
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
      await tester.pumpWidget(
        _app(transitions: rawSwipeBack(_lookPageTransitions)),
      );
      await open(tester);
      final gesture = await drag(tester, 100);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);
      expect(find.text('Open'), findsNothing);
      expect(tester.getTopLeft(find.text('Second')).dx, 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets("without it, the look's map takes no swipe", (tester) async {
      await tester.pumpWidget(_app(transitions: _lookPageTransitions));
      await open(tester);
      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final gesture = await drag(tester, width * .6);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });
}
