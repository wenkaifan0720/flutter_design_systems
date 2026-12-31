import 'dart:async';
import 'dart:ui' show FrameTiming;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/around.dart';
import 'package:liquid_glass_design_ui/src/lull.dart';
import 'package:ui_core/ui_core.dart' show RawLoop;

void main() {
  Future<bool> Function(int ms) watch(
    WidgetTester tester,
    Lull lull, {
    bool soon = false,
  }) {
    var come = false;
    lull.next(soon: soon).then((_) => come = true);
    return (ms) async {
      for (var t = 0; t < ms; t += 10) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      return come;
    };
  }

  Future<Lull> start(
    WidgetTester tester, [
    Widget child = const SizedBox.expand(),
    Around? around,
    Duration? most,
    bool briefly = false,
  ]) async {
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: child),
    );
    final lull = Lull(around, most, briefly);
    addTearDown(lull.dispose);
    return lull;
  }

  testWidgets('comes at once while nobody does anything', (tester) async {
    expect(await watch(tester, await start(tester))(20), true);
  });

  testWidgets('waits until a mouse has come to rest', (tester) async {
    final lull = await start(tester),
        mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    await mouse.moveTo(const Offset(20, 10));
    final after = watch(tester, lull);
    for (var i = 3; i < 10; i++) {
      expect(await after(200), false);
      await mouse.moveTo(Offset(i * 10, 10));
    }
    expect(await after(200), false);
    expect(await after(200), true);
  });

  testWidgets('a mouse that moves on after a click shortens nothing', (
    tester,
  ) async {
    final lull = await start(tester),
        mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    await mouse.down(const Offset(10, 10));
    await mouse.up();
    await mouse.moveTo(const Offset(60, 10));
    final after = watch(tester, lull);
    expect(await after(900), false);
    expect(await after(200), true);
  });

  testWidgets('after work that can be felt the page has room for a frame', (
    tester,
  ) async {
    final lull = await start(tester);
    for (final (worked, pause) in const [(3, 0), (60, 17), (400, 17)]) {
      final waited = <bool>[];
      Future<void> work() async {
        while (waited.length < 5) {
          waited.add(await lull.next(after: Duration(milliseconds: worked)));
        }
      }

      unawaited(work());
      expect(waited, isEmpty);
      for (var i = 1; i <= 5; i++) {
        if (pause > 0) {
          await tester.pump(Duration(milliseconds: pause - 1));
          expect(waited.length, i - 1);
        }
        await tester.pump(const Duration(milliseconds: 1));
        if (pause > 0) expect(waited, List.filled(i, false));
      }
      expect(waited, List.filled(5, false));
    }
  });

  testWidgets('a finger put down between two pieces of work holds the next', (
    tester,
  ) async {
    final lull = await start(tester);
    expect(await watch(tester, lull)(20), true);
    final after = watch(tester, lull),
        finger = await tester.startGesture(const Offset(50, 50));
    expect(await after(2000), false);
    await finger.up();
    expect(await after(1100), true);
  });

  testWidgets('tells when somebody comes, if only to pass by', (tester) async {
    for (final come in <Future<void> Function()>[
      () async {
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: const Offset(10, 10));
        await mouse.moveTo(const Offset(60, 10));
        await mouse.removePointer();
      },
      () => tester.tapAt(const Offset(50, 50)),
      () => tester.sendKeyEvent(LogicalKeyboardKey.tab),
    ]) {
      final lull = await start(tester);
      var here = false;
      unawaited(lull.visit.then((_) => here = true));
      await tester.pump(const Duration(seconds: 10));
      expect(here, false);
      await come();
      await tester.pump();
      expect(here, true);
    }
  });

  testWidgets('what is done beside the page waits for half a second, whatever '
      'moves', (tester) async {
    final spinner = AnimationController(
      vsync: tester,
      duration: const Duration(seconds: 1),
    )..repeat();
    final lull = await start(
      tester,
      RotationTransition(turns: spinner, child: const SizedBox.expand()),
      null,
      const Duration(seconds: 3),
      true,
    );
    var come = 0;
    Future<void> next() => lull.next(beside: true).then((_) => come++);
    unawaited(next());
    await tester.pump(const Duration(milliseconds: 1));
    expect(come, 1);
    final finger = await tester.startGesture(const Offset(50, 50));
    unawaited(next());
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(come, 1, reason: 'under a finger that rests');
    await finger.up();
    await tester.pump(const Duration(milliseconds: 400));
    expect(come, 1);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(come, 2);
    spinner.dispose();
  });

  testWidgets('gives up beside what never rests', (tester) async {
    final spinner = AnimationController(
      vsync: tester,
      duration: const Duration(seconds: 1),
    )..repeat();
    final lull = await start(
      tester,
      RotationTransition(turns: spinner, child: const SizedBox.expand()),
    );
    var come = 0;
    unawaited(lull.next().then((_) => come++));
    Future<void> wait(int seconds) async {
      for (var i = 0; i < seconds * 2; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    // A pump of half a second lets one look by, so a minute of looks takes ten.
    await wait(580);
    expect((come, lull.over), (0, false));
    await wait(700);
    expect((come, lull.over), (1, true));
    unawaited(lull.next().then((_) => come++));
    unawaited(lull.settled().then((_) => come++));
    await tester.pump(const Duration(milliseconds: 20));
    expect(come, 3, reason: 'and waits for nothing after that');
    spinner.dispose();
  });

  testWidgets('counts from the last touch however seldom it looks', (
    tester,
  ) async {
    final lull = await start(tester),
        finger = await tester.startGesture(const Offset(50, 50));
    var come = false;
    unawaited(lull.next().then((_) => come = true));
    Future<bool> wait(int ms) async {
      for (var t = 0; t < ms; t += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      return come;
    }

    // After a minute it looks once a second. The finger goes just before it does.
    expect(await wait(62900), false);
    await finger.up();
    expect(await wait(900), false);
    expect(await wait(1100), true);
  });

  testWidgets('can be ended, for all that wait', (tester) async {
    final lull = await start(tester), other = Lull();
    addTearDown(other.dispose);
    await tester.startGesture(const Offset(50, 50));
    var come = 0;
    unawaited(lull.next().then((_) => come++));
    unawaited(other.next(beside: true).then((_) => come++));
    await tester.pump(const Duration(seconds: 3));
    expect(come, 0);
    Lull.end();
    // No time goes by: a test that ends here has no timer left.
    await tester.pump();
    expect((come, lull.over, other.over), (2, true, true));
  });

  testWidgets('waits as long as something is pressed, and a second longer', (
    tester,
  ) async {
    final lull = await start(tester),
        finger = await tester.startGesture(const Offset(50, 50)),
        after = watch(tester, lull);
    expect(await after(5000), false);
    await finger.up();
    expect(await after(900), false);
    expect(await after(200), true);
  });

  testWidgets('waits until a thrown list has come to rest', (tester) async {
    final lull = await start(
      tester,
      ListView(
        children: [for (var i = 0; i < 400; i++) const SizedBox(height: 60)],
      ),
    );
    await tester.fling(find.byType(ListView), const Offset(0, -300), 3000);
    final after = watch(tester, lull);
    expect(await after(900), false);
    expect(tester.binding.hasScheduledFrame, true);
    await tester.pumpAndSettle();
    expect(await after(1100), true);
  });

  testWidgets('waits while somebody types or turns the wheel', (tester) async {
    final lull = await start(tester),
        mouse = TestPointer(7, PointerDeviceKind.mouse)
          ..hover(const Offset(50, 50));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    final after = watch(tester, lull);
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      expect(await after(200), false);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 20)));
      expect(await after(200), false);
    }
    expect(await after(700), false);
    expect(await after(200), true);
  });

  testWidgets('within another page it waits until that page is read', (
    tester,
  ) async {
    final page = _Page(),
        lull = await start(tester, const SizedBox.expand(), page);
    var after = watch(tester, lull);
    expect(await after(2900), false);
    page.stir!();
    expect(await after(2900), false);
    expect(await after(200), true);
    after = watch(tester, lull);
    expect(await after(20), true);
    page.stir!();
    after = watch(tester, lull);
    expect(await after(2900), false);
    expect(await after(200), true);
    final second = _Page();
    Lull(second).dispose();
    expect(second.stir, null);
  });

  testWidgets('within another page a touch of the app is what counts', (
    tester,
  ) async {
    final after = watch(
      tester,
      await start(tester, const SizedBox.expand(), _Page()),
    );
    await tester.tapAt(const Offset(50, 50));
    expect(await after(900), false);
    expect(await after(200), true);
  });

  testWidgets('within another page it waits until it is in view', (
    tester,
  ) async {
    final page = _Page()..inView = false,
        after = watch(
          tester,
          await start(tester, const SizedBox.expand(), page),
        );
    expect(await after(5000), false);
    page.inView = true;
    expect(await after(100), true);
  });

  testWidgets('the main thing on a page waits as on one of its own', (
    tester,
  ) async {
    final page = _Page()..main = true,
        lull = await start(tester, const SizedBox.expand(), page);
    expect(await watch(tester, lull)(20), true);
    page.stir!();
    final after = watch(tester, lull);
    expect(await after(900), false);
    expect(await after(200), true);
  });

  testWidgets('of two apps on a page one at a time works', (tester) async {
    final apps = <_Page>[],
        one = _Page(apps),
        two = _Page(apps),
        first = await start(tester, const SizedBox.expand(), one),
        second = Lull(two);
    expect(await watch(tester, first)(3100), true);
    var after = watch(tester, second);
    expect(await after(5000), false);
    // The first goes on; then it is scrolled away; then it is back, while the second is at work.
    expect(await watch(tester, first)(20), true);
    expect(await after(1000), false);
    one.inView = false;
    final back = watch(tester, first);
    expect(await back(200), false);
    expect(await after(100), true);
    one.inView = true;
    expect(await back(5000), false);
    second.dispose();
    expect(await back(100), true);
    // Both hear of what is done in either.
    for (final page in [one, two]) {
      page.stir?.call();
    }
    after = watch(tester, first);
    expect(await after(2900), false);
    expect(await after(200), true);
  });

  testWidgets('an app that never rests keeps no other from its turn', (
    tester,
  ) async {
    final apps = <_Page>[],
        lull = await start(tester, const SizedBox.expand(), _Page(apps)),
        other = _Page(apps);
    expect(await watch(tester, lull)(3100), true);
    expect(other.turn(), false);
    await tester.pumpWidget(const _Spinner());
    final after = watch(tester, lull);
    expect(await after(200), false);
    expect(other.turn(), true);
    other.leave();
    await tester.pumpWidget(const SizedBox.expand());
    expect(await after(100), true);
  });

  test('an app that shows on half of the window is the main thing there', () {
    for (final (left, top, width, height, window, main) in const [
      // A study app under a page's bar, and beside its menu.
      (0.0, 153.0, 402.0, 721.0, Size(402, 874), true),
      (27.0, 113.0, 907.0, 680.0, Size(1280, 820), true),
      (19.0, 113.0, 837.0, 445.0, Size(874, 402), true),
      // An example in an article: under its first words, and further down.
      (315.0, 663.0, 880.0, 470.0, Size(1280, 820), false),
      (18.0, 272.0, 486.0, 680.0, Size(820, 1180), false),
      (6.0, 872.0, 390.0, 470.0, Size(402, 874), false),
      (0.0, 2000.0, 1280.0, 820.0, Size(1280, 820), false),
    ]) {
      expect(isMain(Rect.fromLTWH(left, top, width, height), window), main);
    }
  });

  testWidgets('waits until the last frame has been drawn', (tester) async {
    Lull.frames = true;
    addTearDown(() => Lull.frames = false);
    final number = tester.platformDispatcher.frameData.frameNumber;
    void tell(int number) => tester.platformDispatcher.onReportTimings!([
      FrameTiming(
        vsyncStart: 0,
        buildStart: 0,
        buildFinish: 0,
        rasterStart: 0,
        rasterFinish: 0,
        rasterFinishWallTime: 0,
        frameNumber: number,
      ),
    ]);
    final lull = await start(tester), after = watch(tester, lull);
    expect(await after(90), false);
    expect(tester.binding.hasScheduledFrame, false);
    // No news: it asks for a frame that brings them, as soon as a browser would tell.
    await tester.binding.delayed(const Duration(milliseconds: 20));
    expect(tester.binding.hasScheduledFrame, true);
    await tester.pump();
    tell(number - 1);
    expect(await after(100), false);
    tell(number);
    expect(await after(100), true);
    expect(await watch(tester, lull)(10), true);
  });

  testWidgets('what is asked for soon waits for no spinner for good', (
    tester,
  ) async {
    final lull = await start(
          tester,
          const _Spinner(),
          null,
          const Duration(seconds: 3),
        ),
        after = watch(tester, lull, soon: true);
    expect(await after(1500), false);
    expect(await after(1000), true);
    // The next piece of work comes a second later: two in a row would be seen in what moves.
    final second = watch(tester, lull, soon: true);
    expect(await second(900), false);
    expect(await second(200), true);
    await tester.tapAt(const Offset(200, 200));
    final next = watch(tester, lull, soon: true);
    expect(await next(2500), false);
    expect(await next(1000), true);
    final other = watch(tester, lull);
    expect(await other(10000), false);
    await tester.pumpWidget(const SizedBox.expand());
    expect(await other(100), true);
  });

  testWidgets('of what is brief one follows another beside a spinner too', (
    tester,
  ) async {
    Lull.frames = true;
    addTearDown(() => Lull.frames = false);
    final lull = await start(
          tester,
          const _Spinner(),
          null,
          const Duration(seconds: 3),
          true,
        ),
        after = watch(tester, lull, soon: true);
    expect(await after(1500), false);
    expect(await after(1000), true);
    for (var i = 0; i < 5; i++) {
      expect(await watch(tester, lull, soon: true)(20), true);
    }
    await tester.tapAt(const Offset(200, 200));
    final next = watch(tester, lull, soon: true);
    expect(await next(2500), false);
    expect(await next(1000), true);
  });

  testWidgets('waits for the last of the words that arrive', (tester) async {
    const words = 'A stop would be seen in words that are read as they come';
    Widget answer(int count) => Directionality(
      textDirection: TextDirection.ltr,
      child: GlassArrivingText(
        words.split(' ').take(count).join(' '),
        done: count == 12,
        isNew: true,
      ),
    );
    for (final briefly in [false, true]) {
      final lull = await start(
        tester,
        answer(2),
        null,
        const Duration(seconds: 3),
        briefly,
      );
      final after = watch(tester, lull, soon: true);
      for (var i = 3; i <= 12; i++) {
        expect(await after(500), false, reason: 'before word $i');
        await tester.pumpWidget(answer(i));
      }
      // The last one takes a third of a second.
      expect(await after(1200), false);
      expect(await after(300), true);
      await tester.pumpWidget(const SizedBox.expand());
    }
  });

  testWidgets('waits while a spinner turns, however long', (tester) async {
    final lull = await start(tester, const _Spinner()),
        after = watch(tester, lull);
    expect(await after(10000), false);
    await tester.pumpWidget(const SizedBox.expand());
    expect(await after(100), true);
  });

  testWidgets('waits while something turns in steps, also between two of them, '
      'and for no blink', (tester) async {
    final lull = await start(tester, const _Steps(16));
    var come = false, between = 0;
    lull.next().then((_) => come = true).ignore();
    for (var i = 0; i < 500; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      if (!tester.binding.hasScheduledFrame) between++;
      expect(come, false, reason: 'after ${i * 10} ms');
    }
    expect(between, greaterThan(200), reason: 'most of the time it rests');
    await tester.pumpWidget(const SizedBox.expand());
    await tester.pump(const Duration(milliseconds: 100));
    expect(come, true);

    // A caret: half a second there, half a second gone.
    final other = await start(tester, const _Steps(2));
    await tester.pump(const Duration(milliseconds: 100));
    expect(await watch(tester, other)(600), true);
  });
}

class _Page implements Around {
  _Page([this._apps]);

  // The apps on it, of which the first has the turn.
  final List<_Page>? _apps;

  void Function()? stir;

  var inView = true;

  @override
  bool main = false;

  @override
  void listen(void Function() stirred) => stir = stirred;

  @override
  bool turn() {
    if (!inView) {
      rest();
      return false;
    }
    if (_apps case final apps?) {
      if (apps.isEmpty) apps.add(this);
      return apps.first == this;
    }
    return true;
  }

  @override
  void rest() => _apps?.remove(this);

  @override
  void leave() {
    rest();
    stir = null;
  }
}

class _Spinner extends StatefulWidget {
  const _Spinner();

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _turn, child: const SizedBox.expand());
}

// Turns once a second in so many steps, and asks for a frame at each.
class _Steps extends StatefulWidget {
  const _Steps(this.steps);

  final int steps;

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> with SingleTickerProviderStateMixin {
  late final _loop = RawLoop(
    vsync: this,
    time: const Duration(seconds: 1),
    steps: widget.steps,
  )..start();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _StepsPainter(_loop),
    child: const SizedBox.expand(),
  );
}

class _StepsPainter extends CustomPainter {
  _StepsPainter(this.loop) : super(repaint: loop);

  final RawLoop loop;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset(loop.step * 10, 0) & const Size.square(10),
    Paint(),
  );

  @override
  bool shouldRepaint(_StepsPainter old) => old.loop != loop;
}
