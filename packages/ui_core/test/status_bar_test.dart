// RawStatusBarScrollToTop: a status-bar tap scrolls the screen in front to
// its top on iOS and macOS, as Material's Scaffold does (its tests in
// material_ui's scaffold_test.dart: 'Tapping the status bar scrolls to top
// with ease out curve animation', 'status bar tap only scrolls the
// foregrounded primary controller', 'Top of Scaffold is not blocked').
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _apple = TargetPlatformVariant(<TargetPlatform>{
  TargetPlatform.iOS,
  TargetPlatform.macOS,
});

const _others = TargetPlatformVariant(<TargetPlatform>{
  TargetPlatform.android,
  TargetPlatform.fuchsia,
  TargetPlatform.linux,
  TargetPlatform.windows,
});

/// A screen: a title over 20 rows of 100, scrolled 1000 down, its list on
/// its own primary scroll controller (as a page route gives one).
class _Screen extends StatefulWidget {
  const _Screen({this.onTitle});

  final VoidCallback? onTitle;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  final ScrollController _controller = ScrollController(
    initialScrollOffset: 1000,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PrimaryScrollController(
    controller: _controller,
    child: RawStatusBarScrollToTop(
      child: Column(
        children: [
          GestureDetector(
            onTap: widget.onTitle,
            child: const SizedBox(height: 56, child: Text('Title')),
          ),
          Expanded(
            child: ListView.builder(
              primary: true,
              itemCount: 20,
              itemBuilder: (context, index) =>
                  SizedBox(height: 100, child: Text('$index')),
            ),
          ),
        ],
      ),
    ),
  );
}

/// An app of [routes] pages (the last in front) with a 25-high status bar.
Widget _app({
  int routes = 1,
  TargetPlatform? platform,
  double top = 25,
  VoidCallback? onTitle,
}) {
  Widget app = WidgetsApp(
    color: const Color(0xFF000000),
    builder: (context, navigator) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: EdgeInsets.only(top: top)),
      child: navigator!,
    ),
    onGenerateInitialRoutes: (initialRoute) => [
      for (var i = 0; i < routes; i++)
        RawPageRoute<void>(
          transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
          builder: (context) => _Screen(onTitle: onTitle),
        ),
    ],
    onGenerateRoute: (settings) => null,
  );
  if (platform != null) {
    app = RawPlatformScope(platform: platform, child: app);
  }
  return app;
}

List<ScrollableState> _lists(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable, skipOffstage: false))
    .toList();

void main() {
  testWidgets(
    'a status-bar tap scrolls the primary scroll view to the top, in a '
    "second on Material's ease-out curve",
    (tester) async {
      // Material's stops: Curves.easeOutCirc at each quarter second.
      final stops = <double>[0.842, 0.959, 0.993, 1.0];
      await tester.pumpWidget(_app());
      final list = _lists(tester).single;

      tester.simulateStatusBarTap();
      await tester.pump(Duration.zero);
      expect(list.position.pixels, 1000);
      for (final (i, stop) in stops.indexed) {
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          list.position.pixels.toInt(),
          (1000 * (1 - stop)).toInt(),
          reason: 'stop $i',
        );
      }
      expect(list.position.pixels, 0);
    },
    variant: _apple,
  );

  testWidgets('elsewhere a status-bar tap leaves it, without an error', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    final list = _lists(tester).single;
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(list.position.pixels, 1000);
    expect(tester.takeException(), isNull);
  }, variant: _others);

  testWidgets('only the screen in front scrolls', (tester) async {
    await tester.pumpWidget(_app(routes: 2));
    final [back, front] = _lists(tester);
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(back.position.pixels, 1000);
    expect(front.position.pixels, 0);
  }, variant: _apple);

  testWidgets('with no status bar above the screen, a tap leaves it', (
    tester,
  ) async {
    await tester.pumpWidget(_app(top: 0));
    final list = _lists(tester).single;
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(list.position.pixels, 1000);
  }, variant: _apple);

  testWidgets(
    'a screen under a header scrolls, and one under another screen is '
    'left',
    (tester) async {
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, navigator) => MediaQuery(
            // The header has taken the status bar's room.
            data: MediaQuery.of(context).copyWith(padding: EdgeInsets.zero),
            child: const Column(
              children: [
                SizedBox(height: 100, child: Text('Header')),
                Expanded(child: _Screen()),
                Expanded(child: _Screen()),
              ],
            ),
          ),
        ),
      );
      final [upper, lower] = _lists(tester);
      tester.simulateStatusBarTap();
      await tester.pumpAndSettle();
      expect(upper.position.pixels, 0);
      expect(lower.position.pixels, 1000);
    },
    variant: _apple,
  );

  testWidgets(
    "it follows RawPlatformScope's platform, as Scaffold follows its theme's",
    (tester) async {
      final apple = switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.macOS => true,
        _ => false,
      };
      // The other kind of platform than the device's.
      await tester.pumpWidget(
        _app(platform: apple ? TargetPlatform.android : TargetPlatform.iOS),
      );
      final list = _lists(tester).single;
      tester.simulateStatusBarTap();
      await tester.pumpAndSettle();
      expect(list.position.pixels, apple ? 1000 : 0);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('a tap at the top of the screen reaches the body', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_app(top: 56, onTitle: () => taps++));
    await tester.tap(find.text('Title'));
    expect(taps, 1);
  }, variant: _apple);

  testWidgets('the body keeps its size and state when the platform changes', (
    tester,
  ) async {
    final body = GlobalKey();
    Widget screen(TargetPlatform platform) => RawPlatformScope(
      platform: platform,
      child: MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: 25)),
        child: Center(
          child: SizedBox(
            width: 300,
            height: 200,
            child: RawStatusBarScrollToTop(child: _Counter(key: body)),
          ),
        ),
      ),
    );
    await tester.pumpWidget(screen(TargetPlatform.android));
    final state = body.currentState;
    expect(tester.getSize(find.byKey(body)), const Size(300, 200));
    await tester.pumpWidget(screen(TargetPlatform.iOS));
    expect(body.currentState, same(state));
    expect(tester.getSize(find.byKey(body)), const Size(300, 200));
  });

  testWidgets('gone from the tree, it no longer listens', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpWidget(const SizedBox());
    tester.simulateStatusBarTap();
    await tester.pump();
    expect(tester.takeException(), isNull);
  }, variant: _apple);

  testWidgets('moved with a global key, it still listens', (tester) async {
    final key = GlobalKey();
    Widget host({required bool wrapped}) => WidgetsApp(
      color: const Color(0xFF000000),
      builder: (context, navigator) {
        final Widget screen = KeyedSubtree(key: key, child: const _Screen());
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: const EdgeInsets.only(top: 25)),
          child: wrapped ? Center(child: screen) : screen,
        );
      },
    );
    await tester.pumpWidget(host(wrapped: false));
    await tester.pumpWidget(host(wrapped: true));
    await tester.pumpWidget(host(wrapped: false));
    final list = _lists(tester).single;
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(list.position.pixels, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("the first page of a shell's branch answers it, and only the "
      'branch in front', (tester) async {
    var place = 0;
    Widget list(BuildContext context) =>
        ListView(children: const [SizedBox(height: 3000)]);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: const EdgeInsets.only(top: 25)),
          child: Overlay.wrap(
            child: StatefulBuilder(
              builder: (context, setState) => RawAdaptiveShell.branches(
                mode: RawNavigationMode.bar,
                destinations: const [
                  RawNavigationDestination(label: 'Today', icon: SizedBox()),
                  RawNavigationDestination(label: 'Tasks', icon: SizedBox()),
                ],
                selectedIndex: place,
                onDestinationSelected: (chosen) =>
                    setState(() => place = chosen),
                destinationBuilder: (context, destination, _) =>
                    SizedBox(height: 40, child: Text(destination.label)),
                navigationBuilder: (context, details) =>
                    Row(children: details.destinations),
                branches: [list, list],
              ),
            ),
          ),
        ),
      ),
    );
    final today = _lists(tester).single.position..jumpTo(500);
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    final tasks = _lists(
      tester,
    ).map((list) => list.position).firstWhere((at) => at != today)..jumpTo(500);
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(tasks.pixels, 0);
    expect(today.pixels, 500);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  const phones = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  for (final given in [true, false]) {
    testWidgets('with a sheet open it leads the list in the sheet to its top, '
        "${given ? "by the sheet's controller" : 'by the primary one'}", (
      tester,
    ) async {
      await _open(
        tester,
        RawBottomSheetRoute<void>(
          builder: (context, details) => SizedBox(
            height: 300,
            child: ListView(
              controller: given ? details.scrollController : null,
              children: const [SizedBox(height: 2000)],
            ),
          ),
        ),
      );
      final [page, sheet] = _lists(tester);
      sheet.position.jumpTo(400);
      await tester.pump();
      tester.simulateStatusBarTap();
      await tester.pumpAndSettle();
      final phone = defaultTargetPlatform;
      expect(sheet.position.pixels, phone == TargetPlatform.iOS ? 0 : 400);
      expect(page.position.pixels, 1000);
    }, variant: phones);
  }

  testWidgets('so it leads a RawScrollingBody in the sheet', (tester) async {
    await _open(
      tester,
      RawBottomSheetRoute<void>(
        builder: (context, details) => const SizedBox(
          height: 300,
          child: RawScrollingBody(
            minChildHeight: 100,
            childMayScroll: true,
            child: SizedBox(height: 2000, child: Text('Form')),
          ),
        ),
      ),
    );
    final form = Scrollable.of(tester.element(find.text('Form'))).position
      ..jumpTo(400);
    await tester.pump();
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(form.pixels, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  group('a list beside its detail:', () {
    final list = ScrollController(), detail = ScrollController();

    Widget pane(ScrollController controller, {bool answers = true}) {
      final page = RawStatusBarScrollToTop(
        child: ListView(
          controller: controller,
          children: const [SizedBox(height: 3000)],
        ),
      );
      return answers
          ? PrimaryScrollController(controller: controller, child: page)
          : PrimaryScrollController.none(child: page);
    }

    Future<void> show(
      WidgetTester tester, {
      double side = 320,
      bool detailAnswers = true,
      Widget? open,
    }) async {
      tester.view
        ..physicalSize = const Size(834, 1112)
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WidgetsApp(
          key: ValueKey(side),
          color: const Color(0xFF000000),
          onGenerateRoute: (settings) => RawPageRoute<void>(
            transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
            builder: (context) => Row(
              children: [
                SizedBox(width: side, child: pane(list)),
                Expanded(
                  child: Stack(
                    children: [
                      pane(detail, answers: detailAnswers),
                      ?open,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      list.jumpTo(400);
      detail.jumpTo(400);
      await tester.pump();
    }

    Future<void> tap(WidgetTester tester) async {
      tester.simulateStatusBarTap();
      await tester.pumpAndSettle();
    }

    testWidgets('the one under the middle of the top edge scrolls', (
      tester,
    ) async {
      await show(tester);
      await tap(tester);
      expect((list.offset, detail.offset), (400, 0));
      await show(tester, side: 500);
      await tap(tester);
      expect((list.offset, detail.offset), (0, 400));
    }, variant: _apple);

    testWidgets('where that one is not to scroll, the one in the corner does', (
      tester,
    ) async {
      await show(tester, detailAnswers: false);
      await tap(tester);
      expect((list.offset, detail.offset), (0, 400));
    }, variant: _apple);

    testWidgets('neither scrolls under an open menu, and the detail does once '
        'it is closed', (tester) async {
      await show(
        tester,
        open: Positioned(
          top: 200,
          left: 40,
          child: RawPopover(
            anchorBuilder: (context, details) => RawButton(
              onPressed: details.toggle,
              builder: (context, states, _) => const Text('Open'),
            ),
            overlayBuilder: (context, details) =>
                const SizedBox(width: 200, height: 100, child: Text('Menu')),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsOne);
      await tap(tester);
      expect((list.offset, detail.offset), (400, 400));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsNothing);
      await tap(tester);
      expect((list.offset, detail.offset), (400, 0));
    }, variant: _apple);

    testWidgets('neither scrolls under a sheet or a dialog; what is in the '
        'sheet does', (tester) async {
      await show(tester);
      final navigator = Navigator.of(tester.element(find.byType(Row)));
      navigator
          .push(
            RawBottomSheetRoute<void>(
              builder: (context, details) => SizedBox(
                height: 900,
                child: ListView(
                  controller: details.scrollController,
                  children: const [
                    SizedBox(height: 2000, child: Text('In it')),
                  ],
                ),
              ),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      final sheet = Scrollable.of(tester.element(find.text('In it'))).position
        ..jumpTo(400);
      await tester.pump();
      await tap(tester);
      expect((list.offset, detail.offset, sheet.pixels), (400, 400, 0));
      navigator.pop();
      await tester.pumpAndSettle();
      navigator
          .push(
            RawBottomSheetRoute<void>(
              builder: (context, details) =>
                  const SizedBox(height: 300, child: Text('Nothing to scroll')),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      await tap(tester);
      expect((list.offset, detail.offset), (400, 400));
    }, variant: _apple);
  });

  testWidgets('a press under the status bar beside a sheet closes it', (
    tester,
  ) async {
    await _open(
      tester,
      RawBottomSheetRoute<void>(
        builder: (context, details) =>
            const SizedBox(height: 300, child: Text('Sheet')),
      ),
    );
    await tester.tapAt(const Offset(200, 10));
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsNothing);
  }, variant: phones);

  testWidgets('a sheet under another is left', (tester) async {
    Route<void> sheet() => RawBottomSheetRoute<void>(
      builder: (context, details) => SizedBox(
        height: 300,
        child: ListView(
          controller: details.scrollController,
          children: const [SizedBox(height: 2000)],
        ),
      ),
    );
    await _open(tester, sheet());
    Navigator.of(tester.element(find.text('Title'))).push(sheet());
    await tester.pumpAndSettle();
    final [_, under, over] = _lists(tester);
    under.position.jumpTo(400);
    over.position.jumpTo(400);
    await tester.pump();
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(under.position.pixels, 400);
    expect(over.position.pixels, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}

/// A page whose list is 1000 down, and [route] over it.
Future<void> _open(WidgetTester tester, Route<void> route) async {
  await tester.pumpWidget(_app());
  Navigator.of(tester.element(find.text('Title'))).push(route);
  await tester.pumpAndSettle();
}

class _Counter extends StatefulWidget {
  const _Counter({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
