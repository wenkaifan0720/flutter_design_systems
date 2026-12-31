// What RawLoopBuilder builds, and that nothing asks for frames while it is out of
// sight.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _frame = Duration(microseconds: 16667);
const _second = Duration(seconds: 1);

// The frames asked for in a second of 60.
Future<int> _frames(WidgetTester tester) async {
  var asked = 0;
  for (var i = 0; i < 60; i++) {
    await tester.binding.delayed(_frame);
    if (!tester.binding.hasScheduledFrame) continue;
    asked++;
    await tester.pump();
  }
  return asked;
}

// The frames it asks for once it had time to see that it is out of sight.
Future<int> _framesLater(WidgetTester tester) async {
  await _frames(tester);
  return _frames(tester);
}

Widget _bare(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(data: const MediaQueryData(), child: child),
);

void main() {
  late List<double> seen;
  setUp(() => seen = []);

  Widget loop({
    Duration time = _second,
    bool running = true,
    int? steps,
    bool together = false,
    List<double>? into,
    Widget? child,
  }) => RawLoopBuilder(
    time: time,
    running: running,
    steps: steps,
    together: together,
    builder: (context, value, child) {
      (into ?? seen).add(value);
      return SizedBox(width: 20, height: 20 + value, child: child);
    },
    child: child,
  );

  // Whether it went on from [before] as if it had been in sight for [gone].
  void expectWentOn(double before, Duration gone) {
    final off = (seen.last - before - gone.inMicroseconds / 1e6) % 1;
    expect(off > .5 ? 1 - off : off, lessThan(.05));
  }

  testWidgets('a frame of it paints nothing round it', (tester) async {
    final around = GlobalKey();
    await tester.pumpWidget(
      _bare(
        Center(
          key: around,
          child: RawLoopBuilder(
            time: _second,
            builder: (context, turn, _) => ColoredBox(
              color: Color.fromRGBO(0, 0, 0, turn),
              child: const SizedBox.square(dimension: 20),
            ),
          ),
        ),
      ),
    );
    final painted = <RenderObject>[];
    debugOnProfilePaint = painted.add;
    await tester.pump(_second ~/ 4);
    debugOnProfilePaint = null;
    expect(painted, isNotEmpty);
    // Center would paint it again.
    expect(
      painted,
      isNot(contains(tester.renderObject(find.byType(RawLoopBuilder)))),
    );
  });

  testWidgets('its steps can come and go', (tester) async {
    await tester.pumpWidget(_bare(Center(child: loop())));
    await tester.pumpWidget(_bare(Center(child: loop(steps: 7))));
    expect(await _frames(tester), inInclusiveRange(6, 9));
    await tester.pumpWidget(_bare(Center(child: loop())));
    expect(await _frames(tester), greaterThan(57));
  });

  testWidgets('it counts from the frame it is built in', (tester) async {
    await tester.pumpWidget(_bare(loop(into: seen)));
    await tester.pump(_second ~/ 4);
    expect(seen.last, closeTo(.25, .001));
  });

  testWidgets('it builds each frame, from 0 to 1, and not its child', (
    tester,
  ) async {
    var built = 0;
    await tester.pumpWidget(
      _bare(
        loop(
          child: Builder(
            builder: (context) {
              built++;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(await _frames(tester), greaterThan(57));
    expect(seen.first, 0);
    expect(seen.length, greaterThan(57));
    for (var i = 2; i < seen.length; i++) {
      expect((seen[i] - seen[i - 1]) % 1, closeTo(1 / 60, .002));
    }
    expect(built, 1);
  });

  testWidgets('with steps it builds once for each, with the start of it', (
    tester,
  ) async {
    await tester.pumpWidget(_bare(loop(steps: 7)));
    expect(await _frames(tester), inInclusiveRange(6, 9));
    expect(seen.toSet(), {for (var i = 0; i < 7; i++) i / 7});
  });

  testWidgets('it stands still where it is while it does not run', (
    tester,
  ) async {
    await tester.pumpWidget(_bare(loop(running: false)));
    expect(await _frames(tester), 0);
    expect(seen, [0]);
    await tester.pumpWidget(_bare(loop()));
    for (var i = 0; i < 20; i++) {
      await tester.pump(_frame);
    }
    final held = seen.last;
    expect(held, closeTo(.3, .04));
    await tester.pumpWidget(_bare(loop(running: false)));
    expect(await _framesLater(tester), 0);
    expect(seen.last, closeTo(held, .02));
    await tester.pumpWidget(_bare(loop()));
    await tester.pump(_frame);
    await tester.pump(_frame);
    expect(seen.last, closeTo(held + .03, .04));
  });

  testWidgets('together they are at one moment, whenever they started', (
    tester,
  ) async {
    final one = <double>[], other = <double>[];
    Widget both(bool two) => _bare(
      Column(
        children: [
          loop(together: true, into: one),
          if (two) loop(together: true, into: other),
        ],
      ),
    );
    await tester.pumpWidget(both(false));
    await tester.pump(const Duration(milliseconds: 270));
    await tester.pumpWidget(both(true));
    expect(other.last, one.last);
    await tester.pump(const Duration(milliseconds: 110));
    expect(other.last, one.last);
    expect(one.last, isNot(one.first));
  });

  for (final (view, name) in [
    (0, 'a list'),
    (1, 'a page that scrolls as a whole'),
    (2, 'such a page, with a layer of its own'),
  ]) {
    testWidgets('scrolled away in $name it rests, and comes back where it '
        'would be', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final part = Align(heightFactor: 1, child: loop());
      const more = SizedBox(height: 4000);
      await tester.pumpWidget(
        _bare(switch (view) {
          0 => ListView(
            controller: scroll,
            // Laid out far away, so that it stays though it is out of sight.
            // ignore: deprecated_member_use
            cacheExtent: 1e6,
            children: [part, more],
          ),
          _ => SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                if (view == 2) RepaintBoundary(child: part) else part,
                more,
              ],
            ),
          ),
        }),
      );
      expect(await _framesLater(tester), greaterThan(57));
      final before = seen.last, at = tester.binding.clock.now();
      scroll.jumpTo(3000);
      expect(await _framesLater(tester), 0);
      // Scrolling on, still out of sight, leaves it at rest.
      scroll.jumpTo(2000);
      expect(await _framesLater(tester), 0);
      final built = seen.length;
      scroll.jumpTo(0);
      await tester.pump();
      await tester.pump();
      expect(seen.length, greaterThan(built));
      expectWentOn(before, tester.binding.clock.now().difference(at));
      expect(await _frames(tester), greaterThan(57));
    });
  }

  testWidgets('in a tab that does not show and on a page under another it '
      'rests, also when what is round it builds again', (tester) async {
    Widget tabs(int index) => _bare(
      IndexedStack(
        index: index,
        children: [
          Text('$index'),
          Align(child: loop()),
        ],
      ),
    );
    await tester.pumpWidget(tabs(1));
    expect(await _framesLater(tester), greaterThan(57));
    await tester.pumpWidget(tabs(0));
    expect(await _framesLater(tester), 0);
    await tester.pumpWidget(tabs(0));
    expect(await _framesLater(tester), 0);
    await tester.pumpWidget(tabs(1));
    expect(await _framesLater(tester), greaterThan(57));

    final navigator = GlobalKey<NavigatorState>();
    PageRoute<void> page(Widget child) =>
        PageRouteBuilder<void>(pageBuilder: (context, _, _) => child);
    await tester.pumpWidget(
      _bare(
        Navigator(
          key: navigator,
          onGenerateRoute: (_) => page(Align(child: loop())),
        ),
      ),
    );
    expect(await _framesLater(tester), greaterThan(57));
    navigator.currentState!
        .push(page(const ColoredBox(color: Color(0xFFFFFFFF))))
        .ignore();
    expect(await _framesLater(tester), 0);
    navigator.currentState!.pop();
    expect(await _framesLater(tester), greaterThan(57));
  });
}
