// CarbonApp is the whole app with no Material in the app's code: its
// routes change pages in Carbon's way, night follows brightness (or the
// device), an Arabic locale lays out right to left, a text field's
// selection menu has its words, a dialog and a toast show, a router's pages
// take Carbon's page, and on a desktop a scroll view shows one bar, Carbon's
// (never Material's). The MaterialApp + CarbonHost path is the rest of the
// suite's host (support/host.dart).
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart' show RawMotion;

Widget _page(String title, {Widget? body, bool scroll = true}) => CarbonScreen(
  topBar: CarbonAppBar(title: Text(title)),
  scroll: scroll,
  body: body ?? const SizedBox(),
);

class _Delegate extends RouterDelegate<Object>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Object> {
  final pages = <Page<void>>[CarbonPage<void>(child: _page('Home'))];

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void open(String title) {
    pages.add(CarbonPage<void>(key: ValueKey(title), child: _page(title)));
    notifyListeners();
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: List.of(pages),
    onDidRemovePage: (page) => pages.remove(page),
  );

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}

void main() {
  group("the theme's motion for pages", () {
    CarbonThemeData themed(CarbonMotion motion) =>
        CarbonThemeData.white().copyWith(motion: motion);
    const slow = CarbonMotion(
      page: RawMotion.timed(
        duration: Duration(seconds: 2),
        curve: Curves.linear,
        reverseDuration: Duration(seconds: 1),
      ),
    );

    // Half way through [time] the page is half way in; at its end it is there.
    Future<void> comes(WidgetTester tester, Duration time) async {
      await tester.pump();
      await tester.pump(time ~/ 2);
      final half = tester.getTopLeft(find.text('Stoner')).dx;
      await tester.pump(time ~/ 2);
      await tester.pump();
      final there = tester.getTopLeft(find.text('Stoner')).dx;
      expect(
        half - there,
        moreOrLessEquals(CarbonPageTransitionsBuilder.travel / 2, epsilon: .5),
      );
    }

    testWidgets('is that of a pushed page', (tester) async {
      await tester.pumpWidget(
        CarbonApp(theme: themed(slow), home: _page('Books')),
      );
      final navigator = Navigator.of(tester.element(find.text('Books')));
      navigator.push(CarbonPageRoute<void>(builder: (_) => _page('Stoner')));
      await comes(tester, const Duration(seconds: 2));
      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Stoner'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(find.text('Stoner'), findsNothing);
    });

    testWidgets("is that of a router's page", (tester) async {
      final delegate = _Delegate();
      addTearDown(delegate.dispose);
      await tester.pumpWidget(
        CarbonApp.router(theme: themed(slow), routerDelegate: delegate),
      );
      delegate.open('Stoner');
      await tester.pump();
      await comes(tester, const Duration(seconds: 2));
    });

    testWidgets("gives way to Reduce Motion on a router's page", (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final delegate = _Delegate();
      addTearDown(delegate.dispose);
      await tester.pumpWidget(
        CarbonApp.router(theme: themed(slow), routerDelegate: delegate),
      );
      delegate.open('Stoner');
      await tester.pump();
      await tester.pump();
      final route = ModalRoute.of(tester.element(find.text('Stoner')))!;
      expect(
        route.transitionDuration,
        lessThanOrEqualTo(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('brings a page at once when it is off', (tester) async {
      await tester.pumpWidget(
        CarbonApp(theme: themed(CarbonMotion.off), home: _page('Books')),
      );
      Navigator.of(tester.element(find.text('Books')))
          .push(CarbonPageRoute<void>(builder: (_) => _page('Stoner')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Books'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('home and named routes change pages in Carbon\'s way', (
    tester,
  ) async {
    await tester.pumpWidget(
      CarbonApp(
        home: _page('Books'),
        routes: {'/book': (_) => _page('Stoner')},
      ),
    );
    final home = ModalRoute.of(tester.element(find.text('Books')))!;
    expect(home, isA<CarbonPageRoute<dynamic>>());
    Navigator.of(tester.element(find.text('Books'))).pushNamed('/book');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final book = ModalRoute.of(tester.element(find.text('Stoner')))!;
    expect(book, isA<CarbonPageRoute<dynamic>>());
    expect(book.settings.name, '/book');
    expect(book.transitionDuration, CarbonMotion.moderate02);
    // Through plain paper: early on the new page's words have not come up.
    final words = tester
        .widgetList<Opacity>(
          find.ancestor(
            of: find.text('Stoner'),
            matching: find.byType(Opacity),
          ),
        )
        .map((o) => o.opacity);
    expect(words, contains(lessThan(1)));
    await tester.pumpAndSettle();
    expect(find.text('Stoner'), findsOneWidget);
  });

  testWidgets('night follows brightness, and the device when it is null', (
    tester,
  ) async {
    CarbonColors colors() =>
        CarbonTheme.of(tester.element(find.text('Books'))).colors;
    await tester.pumpWidget(
      CarbonApp(brightness: Brightness.dark, home: _page('Books')),
    );
    expect(colors().background, CarbonColors.dark.background);
    await tester.pumpWidget(CarbonApp(home: _page('Books')));
    await tester.pumpAndSettle();
    expect(colors().background, CarbonColors.light.background);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    expect(colors().background, CarbonColors.dark.background);
    final own = CarbonThemeData(
      colors: CarbonColors.dark.copyWith(interactive: const Color(0xFF6FD1C4)),
    );
    await tester.pumpWidget(CarbonApp(darkTheme: own, home: _page('Books')));
    await tester.pumpAndSettle();
    expect(colors().interactive, const Color(0xFF6FD1C4));
  });

  testWidgets('an Arabic locale lays out right to left, in ui_core\'s words', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CarbonApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: _page('كتب', body: const CarbonListTile(title: Text('ستونر'))),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.text('ستونر'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(
      RawWidgetsLocalizations.of(context).splitViewHandleLabel,
      isNot(const DefaultRawWidgetsLocalizations().splitViewHandleLabel),
    );
    // The row's words stand at its right.
    expect(tester.getTopRight(find.text('ستونر')).dx, greaterThan(300));
  });

  testWidgets("a text field's selection menu has its words", (tester) async {
    final title = TextEditingController(text: 'Stoner');
    addTearDown(title.dispose);
    await tester.pumpWidget(
      CarbonApp(
        home: _page(
          'Add',
          body: CarbonTextField(labelText: 'Title', controller: title),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final field = find.byType(EditableText);
    await tester.longPressAt(tester.getCenter(field));
    await tester.pumpAndSettle();
    expect(
      find.text('Select all').evaluate().isNotEmpty ||
          find.text('Copy').evaluate().isNotEmpty ||
          find.text('Paste').evaluate().isNotEmpty,
      isTrue,
      reason: 'the menu shows its words',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dialog and a toast show', (tester) async {
    await tester.pumpWidget(CarbonApp(home: _page('Books')));
    final context = tester.element(find.text('Books'));
    unawaited(
      showCarbonDialog<void>(
        context: context,
        builder: (context) => CarbonDialog(
          title: const Text('Remove Stoner?'),
          actions: [
            CarbonButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Keep it'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Remove Stoner?'), findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Stoner?'), findsNothing);
    showCarbonToast(context, 'Saved');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets("CarbonApp.router's pages change in Carbon's way", (
    tester,
  ) async {
    final delegate = _Delegate();
    addTearDown(delegate.dispose);
    await tester.pumpWidget(
      CarbonApp.router(routerConfig: RouterConfig(routerDelegate: delegate)),
    );
    expect(find.text('Home'), findsOneWidget);
    delegate.open('Stoner');
    await tester.pumpAndSettle();
    expect(find.text('Stoner'), findsOneWidget);
    expect(
      CarbonTheme.of(tester.element(find.text('Stoner'))).colors.background,
      CarbonColors.light.background,
    );
  });

  testWidgets(
    "on a desktop a scroll view shows one bar, Carbon's pencil thumb, and a "
    'CarbonScrollArea its own alone',
    (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        CarbonApp(
          home: _page(
            'Notes',
            scroll: false,
            body: SizedBox(
              height: 300,
              child: Row(
                children: [
                  Expanded(
                    child: ListView(
                      children: [for (var i = 0; i < 40; i++) Text('Note $i')],
                    ),
                  ),
                  Expanded(
                    child: CarbonScrollArea(
                      controller: scroll,
                      child: ListView(
                        controller: scroll,
                        children: [
                          for (var i = 0; i < 40; i++) Text('Line $i'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bars = tester.widgetList<RawScrollbar>(find.byType(RawScrollbar));
      // The list's bar is the behaviour's; the area's thumb is its own, and
      // no second bar stands on its list.
      expect(
        bars.where((b) => b.radius == Radius.zero && b.thumbColor != null),
        hasLength(1),
      );
      final inArea = find.descendant(
        of: find.byType(CarbonScrollArea),
        matching: find.byWidgetPredicate(
          (w) => w is RawScrollbar && w.thumbColor != null,
        ),
      );
      expect(inArea, findsNothing);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(find.text('Note 3')));
      await tester.pump();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
