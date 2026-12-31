// The clock of what repeats without an end: the frames it asks for, and that
// it stands still while nothing shows it.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _frame = Duration(microseconds: 16667);

// The frames asked for in a second of 60.
Future<int> _frames(WidgetTester tester, {int seconds = 1}) async {
  var asked = 0;
  for (var i = 0; i < 60 * seconds; i++) {
    await tester.binding.delayed(_frame);
    if (!tester.binding.hasScheduledFrame) continue;
    asked++;
    await tester.pump();
  }
  return asked;
}

// For a clock whose readings nobody looks at.
List<double> _unkept() => [];

Widget _bare(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(data: const MediaQueryData(), child: child),
);

void main() {
  setUp(() => RawLoop.onWeb = false);
  tearDown(() => RawLoop.onWeb = kIsWeb);

  testWidgets('in an app it moves with every frame', (tester) async {
    final seen = <double>[];
    await tester.pumpWidget(_bare(Center(child: _Clocked(seen))));
    expect(await _frames(tester), greaterThan(57));
    expect(seen.toSet().length, greaterThan(57));
    expect(seen.last, inInclusiveRange(0, 1));
  });

  for (final (across, time, frames) in [
    (22.0, const Duration(seconds: 1), 30),
    (23.0, const Duration(seconds: 1), 60),
    (44.0, const Duration(seconds: 2), 30),
    (20.0, const Duration(milliseconds: 500), 60),
    (null, const Duration(seconds: 1), 60),
  ]) {
    testWidgets('in a browser one ${across ?? 'of no size'} across, a turn in '
        '$time, takes $frames evenly', (tester) async {
      RawLoop.onWeb = true;
      final seen = <double>[];
      await tester.pumpWidget(
        _bare(
          Center(
            child: _Clocked(seen, across: across, time: time),
          ),
        ),
      );
      await _frames(tester);
      seen.clear();
      final asked = await _frames(tester);
      expect(asked, inInclusiveRange(frames - 1, frames));
      expect(seen.length, asked);
      final each = 1e6 / frames / time.inMicroseconds;
      for (var i = 1; i < seen.length; i++) {
        expect((seen[i] - seen[i - 1]) % 1, closeTo(each, each * .05));
      }
    });
  }

  testWidgets('it tells whether something moves, also between two steps, but '
      'not of a blink or out of sight', (tester) async {
    Future<Set<bool>> told(Widget child) async {
      await tester.pumpWidget(
        _bare(KeyedSubtree(key: UniqueKey(), child: child)),
      );
      await _frames(tester);
      final told = <bool>{};
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 5));
        told.add(RawLoop.anyMoves);
      }
      return told;
    }

    expect(await told(const SizedBox()), {false});
    expect(await told(_Clocked(_unkept())), {true});
    expect(await told(_Clocked(_unkept(), steps: 16)), {true});
    expect(await told(_Clocked(_unkept(), steps: 2)), {false});
    expect(await told(Offstage(child: _Clocked(_unkept()))), {false});
    expect(await told(const SizedBox()), {false});
  });

  for (final web in [false, true]) {
    testWidgets('with steps it asks for a frame a step'
        '${web ? ' in a browser' : ''}', (tester) async {
      RawLoop.onWeb = web;
      final steps = <int>[];
      await tester.pumpWidget(
        _bare(Center(child: _Clocked(const [], stepped: steps, steps: 8))),
      );
      expect(await _frames(tester, seconds: 2), inInclusiveRange(15, 18));
      expect(steps.toSet(), {0, 1, 2, 3, 4, 5, 6, 7});
      for (var i = 1; i < steps.length; i++) {
        expect((steps[i] - steps[i - 1]) % 8, lessThanOrEqualTo(1));
      }
    });

    testWidgets('scrolled away it stands still, and comes back where the clock '
        'has it${web ? ', in a browser' : ''}', (tester) async {
      RawLoop.onWeb = web;
      final scroll = ScrollController(), seen = <double>[];
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        _bare(
          ListView(
            controller: scroll,
            // Laid out far down, so that it stays though it is out of sight.
            // ignore: deprecated_member_use
            cacheExtent: 1e6,
            children: [_Clocked(seen), const SizedBox(height: 4000)],
          ),
        ),
      );
      await _frames(tester);
      final before = seen.last, at = tester.binding.clock.now();
      scroll.jumpTo(3000);
      await _frames(tester);
      expect(await _frames(tester), 0, reason: 'out of sight');
      await tester.pump(const Duration(milliseconds: 300));
      final paints = seen.length;
      scroll.jumpTo(0);
      await tester.pump();
      final gone =
          tester.binding.clock.now().difference(at).inMicroseconds / 1e6;
      expect(seen.length, greaterThan(paints));
      final off = (seen[paints] - before - gone) % 1;
      expect(off > .5 ? 1 - off : off, lessThan(.08));
      expect(await _frames(tester), greaterThan(15), reason: 'it runs again');
    });
  }

  testWidgets('under Offstage, in a tab that does not show and on a page under '
      'another it stands still', (tester) async {
    final off = ValueNotifier(true), pages = PageController();
    addTearDown(off.dispose);
    addTearDown(pages.dispose);
    await tester.pumpWidget(
      _bare(
        ValueListenableBuilder(
          valueListenable: off,
          builder: (context, off, _) =>
              Offstage(offstage: off, child: _Clocked(_unkept())),
        ),
      ),
    );
    await _frames(tester);
    expect(await _frames(tester), 0);
    off.value = false;
    await tester.pump();
    expect(await _frames(tester), greaterThan(57));

    await tester.pumpWidget(
      _bare(
        PageView(
          controller: pages,
          children: [
            _Kept(child: _Clocked(_unkept())),
            const SizedBox(),
          ],
        ),
      ),
    );
    expect(await _frames(tester), greaterThan(57));
    pages.jumpToPage(1);
    await _frames(tester);
    expect(find.byType(_Clocked, skipOffstage: false), findsOne);
    expect(await _frames(tester), 0);

    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _bare(
        Navigator(
          key: navigator,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => _Clocked(_unkept()),
          ),
        ),
      ),
    );
    await _frames(tester);
    expect(await _frames(tester), greaterThan(57));
    unawaited(
      navigator.currentState!.push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) =>
              const ColoredBox(color: Color(0xFFFFFFFF)),
        ),
      ),
    );
    await _frames(tester);
    expect(await _frames(tester), 0);
    navigator.currentState!.pop();
    await _frames(tester);
    expect(await _frames(tester), greaterThan(57));
  });

  testWidgets('it holds where it is stopped, goes on from there, and starts '
      'over', (tester) async {
    final seen = <double>[];
    await tester.pumpWidget(_bare(Center(child: _Clocked(seen))));
    final loop = tester.state<_ClockedState>(find.byType(_Clocked)).loop;
    for (var i = 0; i < 24; i++) {
      await tester.pump(_frame);
    }
    final held = loop.value;
    expect(held, closeTo(.4, .04));
    loop.stop();
    expect(loop.isRunning, isFalse);
    await tester.pump(const Duration(milliseconds: 500));
    expect(loop.value, held);
    loop.start();
    for (var i = 0; i < 6; i++) {
      await tester.pump(_frame);
    }
    expect(loop.value, closeTo(held + .09, .03));
    loop.restart();
    expect(loop.value, 0);
    await tester.pump(_frame);
    await tester.pump(_frame);
    expect(loop.value, closeTo(.02, .02));
  });
}

class _Kept extends StatefulWidget {
  const _Kept({required this.child});

  final Widget child;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

// A round of a second, painted; it keeps what each paint read.
class _Clocked extends StatefulWidget {
  const _Clocked(
    this.seen, {
    this.stepped,
    this.steps,
    this.across,
    this.time = const Duration(seconds: 1),
  });

  final List<double> seen;
  final List<int>? stepped;
  final int? steps;
  final double? across;
  final Duration time;

  @override
  State<_Clocked> createState() => _ClockedState();
}

class _ClockedState extends State<_Clocked>
    with SingleTickerProviderStateMixin {
  late final loop = RawLoop(
    vsync: this,
    time: widget.time,
    steps: widget.steps,
    across: widget.across,
  )..start();

  @override
  void dispose() {
    loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: const Size.square(10),
      painter: _Painter(loop, widget.seen, widget.stepped),
    ),
  );
}

class _Painter extends CustomPainter {
  _Painter(this.loop, this.seen, this.stepped) : super(repaint: loop);

  final RawLoop loop;
  final List<double> seen;
  final List<int>? stepped;

  @override
  void paint(Canvas canvas, Size size) =>
      stepped == null ? seen.add(loop.value) : stepped!.add(loop.step);

  @override
  bool shouldRepaint(_Painter old) => old.loop != loop;
}
