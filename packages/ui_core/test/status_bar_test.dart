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

  testWidgets('a screen not at the top of the window is left', (tester) async {
    // At the top it scrolls; 100 down it is left.
    for (final (down, scrolled) in [(0.0, 0.0), (100.0, 1000.0)]) {
      await tester.pumpWidget(
        WidgetsApp(
          key: ValueKey(down),
          color: const Color(0xFF000000),
          builder: (context, navigator) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: const EdgeInsets.only(top: 25)),
            child: Padding(
              padding: EdgeInsets.only(top: down),
              child: const _Screen(),
            ),
          ),
        ),
      );
      final list = _lists(tester).single;
      tester.simulateStatusBarTap();
      await tester.pumpAndSettle();
      expect(list.position.pixels, scrolled, reason: '$down down');
    }
  }, variant: _apple);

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
