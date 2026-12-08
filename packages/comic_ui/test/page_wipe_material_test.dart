// Under a MaterialApp, a MaterialPageRoute wipes as Comic's pages do once the app's ThemeData names
// comicPageTransitions (the README's set-up): the page stands whole and in place in every frame, revealed from the
// reading start. (Comic's own routes: the example's test/page_wipe_test.dart.)
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

/// A MaterialApp with Comic installed as the README shows, with or without the page change in its own theme.
Widget _app(GlobalKey<NavigatorState> navigator, {required bool themed}) =>
    MaterialApp(
      navigatorKey: navigator,
      theme: themed
          ? ThemeData(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: comicPageTransitions,
              ),
            )
          : null,
      builder: (context, child) =>
          ComicTheme(data: ComicThemeData.offset(), child: child!),
      home: const ComicScaffold(body: Text('The first page')),
    );

Widget _secondPage(BuildContext context) => const ComicScaffold(
  topBar: ComicAppBar(title: Text('The second page')),
  body: Text('Its words'),
);

/// Material's own route, as an app on MaterialApp pushes it.
Route<void> _material() => MaterialPageRoute<void>(builder: _secondPage);

Rect _pageOf(WidgetTester tester, String words) => tester.getRect(
  find
      .ancestor(of: find.text(words), matching: find.byType(ComicScaffold))
      .first,
);

/// A push and its pop each wipe: the page stands whole and in place in every frame, the one under it showing until
/// the wipe is done.
Future<void> _wipes(
  WidgetTester tester,
  NavigatorState navigator,
  Route<void> route,
  String first,
  String second,
) async {
  final screen = tester.getRect(find.byType(Navigator).first);
  expect(_pageOf(tester, first), screen);
  navigator.push(route).ignore();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 60));
  expect(_pageOf(tester, second), screen);
  expect(find.text(first), findsOneWidget);
  expect(tester.hasRunningAnimations, isTrue);
  await tester.pumpAndSettle();
  expect(find.text(first), findsNothing);
  navigator.pop();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 40));
  expect(_pageOf(tester, second), screen);
  expect(_pageOf(tester, first), screen);
  await tester.pumpAndSettle();
  expect(find.text(second), findsNothing);
  expect(tester.hasRunningAnimations, isFalse);
}

void main() {
  testWidgets(
    "a MaterialPageRoute wipes under the README's ThemeData line too",
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(_app(navigator, themed: true));
      expect(
        comicPageTransitions.values,
        everyElement(isA<PageTransitionsBuilder>()),
        reason: "One map for both Materials' PageTransitionsTheme",
      );
      await _wipes(
        tester,
        navigator.currentState!,
        _material(),
        'The first page',
        'Its words',
      );
    },
    variant: TargetPlatformVariant.all(),
  );
}
