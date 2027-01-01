// RawTour: steps, the spotlight and the card beside the target, flips, RTL,
// focus in and back, Escape, announcements, scroll into view, resize,
// Reduce Motion, the barrier, text scale.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

final _search = GlobalKey(debugLabel: 'search');
final _save = GlobalKey(debugLabel: 'save');
final _far = GlobalKey(debugLabel: 'far');
RawTourDetails? _card;

class _Host extends StatefulWidget {
  const _Host({
    this.log,
    this.steps,
    this.saveAtBottom = false,
    this.scrolling = false,
    this.skipFirst = false,
  });

  final List<String>? log;
  final List<RawTourStep>? steps;
  final bool saveAtBottom;
  final bool scrolling;
  final bool skipFirst;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int? step;
  int pressed = 0;
  final FocusNode start = FocusNode(debugLabel: 'start');

  @override
  void dispose() {
    start.dispose();
    super.dispose();
  }

  Widget _button(
    String label,
    VoidCallback? onPressed, {
    Key? key,
    bool autofocus = false,
  }) => RawButton(
    // Keyed, so focus stays on Next as Back appears before it.
    key: key ?? ValueKey(label),
    autofocus: autofocus,
    onPressed: onPressed,
    semanticLabel: label,
    builder: (context, states, child) =>
        SizedBox(width: 100, height: 40, child: Center(child: Text(label))),
  );

  @override
  Widget build(BuildContext context) {
    final page = widget.scrolling
        ? SingleChildScrollView(
            child: Column(
              children: [
                _button('Start', () => setState(() => step = 0)),
                const SizedBox(height: 2000),
                Center(child: _button('Far', () {}, key: _far)),
                const SizedBox(height: 400),
              ],
            ),
          )
        : Stack(
            children: [
              PositionedDirectional(
                start: 16,
                top: 16,
                child: Focus(
                  focusNode: start,
                  child: _button('Search', () => pressed++, key: _search),
                ),
              ),
              PositionedDirectional(
                end: 16,
                top: widget.saveAtBottom ? null : 200,
                bottom: widget.saveAtBottom ? 16 : null,
                child: _button('Save', () {}, key: _save),
              ),
            ],
          );
    return RawTour(
      steps:
          widget.steps ??
          [
            RawTourStep(target: _search, semanticLabel: 'Search'),
            RawTourStep(target: _save, semanticLabel: 'Save'),
            const RawTourStep(semanticLabel: 'All set'),
          ],
      step: step,
      onStepChanged: (next) {
        widget.log?.add('step $next');
        setState(() => step = next);
      },
      onFinish: () => widget.log?.add('finish'),
      onSkip: () => widget.log?.add('skip'),
      cardBuilder: (context, tour) {
        _card = tour;
        return SizedBox(
          width: 200,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.skipFirst) _button('Skip', tour.skip),
              Text(tour.stepLabel),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (tour.back != null) _button('Back', tour.back),
                  _button(
                    tour.isLast ? 'Done' : 'Next',
                    tour.next,
                    autofocus: widget.skipFirst,
                  ),
                ],
              ),
              if (!widget.skipFirst) _button('Skip', tour.skip),
            ],
          ),
        );
      },
      child: page,
    );
  }
}

_HostState _host(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host));

Future<void> _startAt(WidgetTester tester, int step) async {
  _host(tester).setStep(step);
  await tester.pumpAndSettle();
}

extension on _HostState {
  // The test drives the host's step as its app would.
  // ignore: invalid_use_of_protected_member
  void setStep(int? s) => setState(() => step = s);
}

String? _focusedLabel() {
  final ctx = FocusManager.instance.primaryFocus?.context;
  if (ctx == null) return null;
  final button = ctx.findAncestorWidgetOfExactType<RawButton>();
  return button?.semanticLabel;
}

void main() {
  testWidgets('a step: spotlight on the target, the card below it, focus '
      'in the card, the step announced', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(const _Host()));
    tester.takeAnnouncements();
    await _startAt(tester, 0);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    final target = tester.getRect(find.byKey(_search));
    expect(_card!.targetRect, const EdgeInsets.all(8).inflateRect(target));
    expect(_card!.side, RawPopoverSide.below);
    final card = tester.getRect(find.text('Step 1 of 3'));
    expect(card.top, greaterThan(target.bottom));
    expect(_focusedLabel(), 'Next');
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Search, Step 1 of 3'),
    );
    handle.dispose();
  });

  testWidgets('next, back, finish; skip; Escape skips and focus returns', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(harness(_Host(log: log)));
    _host(tester).start.requestFocus();
    await tester.pump();
    await _startAt(tester, 0);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    await _startAt(tester, 2);
    expect(_card!.isLast, isTrue);
    expect(_card!.targetRect, isNull);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(
      log,
      containsAllInOrder(['step 1', 'step 0', 'finish', 'step null']),
    );
    expect(find.text('Step 3 of 3'), findsNothing);
    // Escape skips; focus goes back where it was.
    _host(tester).start.requestFocus();
    await tester.pump();
    await _startAt(tester, 1);
    expect(_host(tester).start.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(log.sublist(log.length - 2), ['skip', 'step null']);
    expect(_host(tester).start.hasFocus, isTrue);
  });

  testWidgets('a control marked autofocus takes the first focus; the one '
      'that moved the tour on keeps it', (tester) async {
    await tester.pumpWidget(harness(const _Host(skipFirst: true)));
    await _startAt(tester, 0);
    expect(_focusedLabel(), 'Next');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(_focusedLabel(), 'Next');
  });

  testWidgets('Tab stays inside the card', (tester) async {
    await tester.pumpWidget(harness(const _Host()));
    await _startAt(tester, 1);
    final seen = <String?>{};
    for (var i = 0; i < 6; i++) {
      seen.add(_focusedLabel());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(seen, {'Back', 'Next', 'Skip'});
  });

  testWidgets('no room below: the card flips above', (tester) async {
    await tester.pumpWidget(harness(const _Host(saveAtBottom: true)));
    await _startAt(tester, 1);
    expect(_card!.side, RawPopoverSide.above);
    final target = tester.getRect(find.byKey(_save));
    final card = tester.getRect(find.byType(Column).last);
    expect(card.bottom, lessThanOrEqualTo(target.top));
  });

  testWidgets('right to left: start-aligned cards line up from the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        _Host(
          steps: [
            RawTourStep(
              target: _search,
              placement: const RawPopoverPlacement(
                gap: 12,
                matchAnchorWidth: false,
              ),
            ),
          ],
        ),
        textDirection: TextDirection.rtl,
      ),
    );
    await _startAt(tester, 0);
    final hole = _card!.targetRect!;
    final card = tester.getRect(find.byType(Column).last);
    expect(card.right, moreOrLessEquals(hole.right));
  });

  testWidgets('the target is scrolled into view', (tester) async {
    await tester.pumpWidget(
      harness(_Host(scrolling: true, steps: [RawTourStep(target: _far)])),
    );
    expect(tester.getRect(find.byKey(_far)).top, greaterThan(600));
    await _startAt(tester, 0);
    final far = tester.getRect(find.byKey(_far));
    expect(far.top, greaterThan(0));
    expect(far.bottom, lessThan(600));
    expect(_card!.targetRect, const EdgeInsets.all(8).inflateRect(far));
  });

  group('a target in full view', () {
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;

    // Scrolled to the end: Far stands at 160, off the middle (300).
    Future<void> atEnd(WidgetTester tester, RawTourStep step) async {
      await tester.pumpWidget(harness(_Host(scrolling: true, steps: [step])));
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await tester.pump();
      expect(tester.getRect(find.byKey(_far)).top, 160);
    }

    testWidgets('with room for its card: nothing scrolls', (tester) async {
      await atEnd(tester, RawTourStep(target: _far));
      final before = position(tester).pixels;
      await _startAt(tester, 0);
      expect(position(tester).pixels, before);
      expect(
        _card!.targetRect,
        const EdgeInsets.all(8).inflateRect(tester.getRect(find.byKey(_far))),
      );
    });

    testWidgets('its card with no room, over the spotlight: scrolled to the '
        'middle', (tester) async {
      // The card above, not flipped; the spotlight wide round the target
      // leaves it too little room there.
      await atEnd(
        tester,
        RawTourStep(
          target: _far,
          padding: const EdgeInsets.all(80),
          placement: const RawPopoverPlacement(
            side: RawPopoverSide.above,
            flip: false,
          ),
        ),
      );
      await _startAt(tester, 0);
      expect(tester.getCenter(find.byKey(_far)).dy, moreOrLessEquals(300));
      final card = tester.getRect(find.byType(Column).last);
      expect(card.bottom, lessThanOrEqualTo(_card!.targetRect!.top));
    });
  });

  testWidgets('a cut-off target glides to the middle; under Reduce Motion it '
      'jumps', (tester) async {
    Future<double> afterTwoFrames({required bool reduce}) async {
      await tester.pumpWidget(
        harness(
          _Host(scrolling: true, steps: [RawTourStep(target: _far)]),
          reduceMotion: reduce,
        ),
      );
      _host(tester).setStep(0);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final at = tester.getCenter(find.byKey(_far)).dy;
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(_far)).dy, moreOrLessEquals(300));
      await tester.pumpWidget(const SizedBox());
      return at;
    }

    expect(await afterTwoFrames(reduce: false), isNot(moreOrLessEquals(300)));
    expect(await afterTwoFrames(reduce: true), moreOrLessEquals(300));
  });

  testWidgets('a resize: the spotlight and the card follow the target', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness(const _Host()));
    await _startAt(tester, 1);
    final before = _card!.targetRect!;
    tester.view.physicalSize =
        const Size(1200, 900) * tester.view.devicePixelRatio;
    await tester.pumpAndSettle();
    final after = _card!.targetRect!;
    expect(after, isNot(before));
    expect(
      after,
      const EdgeInsets.all(8).inflateRect(tester.getRect(find.byKey(_save))),
    );
  });

  testWidgets('the page moves by itself: the spotlight and the card follow', (
    tester,
  ) async {
    // A font or a picture that arrives late, or a list that gets its items,
    // moves the target from inside the page: no scroll, no resize, no
    // rebuild of the tour.
    final top = ValueNotifier<double>(40);
    addTearDown(top.dispose);
    final target = GlobalKey(debugLabel: 'late');
    RawTourDetails? card;
    await tester.pumpWidget(
      harness(
        RawTour(
          steps: [RawTourStep(target: target, semanticLabel: 'Late')],
          step: 0,
          onStepChanged: (_) {},
          cardBuilder: (context, tour) {
            card = tour;
            return const SizedBox(width: 120, height: 40);
          },
          child: ValueListenableBuilder<double>(
            valueListenable: top,
            builder: (context, y, _) => Stack(
              children: [
                Positioned(
                  left: 16,
                  top: y,
                  child: SizedBox(key: target, width: 100, height: 40),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Rect lit() =>
        const EdgeInsets.all(8).inflateRect(tester.getRect(find.byKey(target)));
    expect(card!.targetRect, lit());

    top.value = 140;
    await tester.pumpAndSettle();
    expect(card!.targetRect, lit());
    expect(
      tester.widget<RawTourBarrier>(find.byType(RawTourBarrier)).hole,
      lit(),
    );
  });

  testWidgets('a step at rest asks for no frame', (tester) async {
    await tester.pumpWidget(harness(const _Host()));
    await _startAt(tester, 1);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a step glides; under Reduce Motion it moves at once', (
    tester,
  ) async {
    Future<Rect> holeAfterOneFrame({required bool reduce}) async {
      await tester.pumpWidget(harness(const _Host(), reduceMotion: reduce));
      await _startAt(tester, 0);
      _host(tester).setStep(1);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final painted = tester.widget<RawTourBarrier>(
        find.byType(RawTourBarrier),
      );
      final hole = painted.hole!;
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      return hole;
    }

    final target = await (() async {
      await tester.pumpWidget(harness(const _Host()));
      return const EdgeInsets.all(8)
          .inflateRect(tester.getRect(find.byKey(_save)));
    })();
    expect(await holeAfterOneFrame(reduce: false), isNot(target));
    expect(await holeAfterOneFrame(reduce: true), target);
  });

  testWidgets('the barrier holds pointers; an interactive step lets the '
      'target take them', (tester) async {
    await tester.pumpWidget(harness(const _Host()));
    await _startAt(tester, 0);
    await tester.tap(find.byKey(_search), warnIfMissed: false);
    expect(_host(tester).pressed, 0);
    await tester.pumpWidget(
      harness(
        _Host(steps: [RawTourStep(target: _search, targetInteractive: true)]),
      ),
    );
    await _startAt(tester, 0);
    await tester.tap(find.byKey(_search));
    expect(_host(tester).pressed, 1);
  });

  testWidgets('the screen behind is hidden from a screen reader; the card is '
      'a route named by its step', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(const _Host()));
    expect(find.semantics.byLabel('Save'), findsOne);
    await _startAt(tester, 0);
    expect(find.semantics.byLabel('Save'), findsNothing);
    final card = tester
        .getSemantics(find.bySemanticsLabel('Search, Step 1 of 3'))
        .getSemanticsData();
    expect(card.flagsCollection.scopesRoute, isTrue);
    expect(card.flagsCollection.namesRoute, isTrue);
    handle.dispose();
  });

  testWidgets('200% text: the card lays out inside the screen', (tester) async {
    await tester.pumpWidget(harness(const _Host(), textScale: 2));
    await _startAt(tester, 1);
    expect(tester.takeException(), isNull);
    final card = tester.getRect(find.byType(Column).last);
    expect(card.right, lessThanOrEqualTo(800 - 8));
  });

  group('from step to step,', () {
    final top = GlobalKey(), bottom = GlobalKey();
    late ScrollController scroll;
    Rect? hole;
    setUp(() => scroll = ScrollController());
    tearDown(() => scroll.dispose());

    Widget tour(int step, {bool reduceMotion = false}) => harness(
      RawTour(
        steps: [
          RawTourStep(target: top),
          RawTourStep(target: bottom),
          const RawTourStep(),
        ],
        step: step,
        onStepChanged: (_) {},
        barrierBuilder: (context, now, radius) {
          hole = now;
          return const SizedBox.expand();
        },
        cardBuilder: (context, details) =>
            const SizedBox(width: 200, height: 100, child: Text('card')),
        child: SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              const SizedBox(height: 120),
              SizedBox(key: top, width: 100, height: 40),
              const SizedBox(height: 360),
              SizedBox(key: bottom, width: 100, height: 40),
              const SizedBox(height: 900),
            ],
          ),
        ),
      ),
      reduceMotion: reduceMotion,
    );

    Offset card(WidgetTester tester) => tester.getCenter(find.text('card'));

    // The longest way of the card within a frame, and all of it.
    Future<(double, double)> way(WidgetTester tester, Widget to) async {
      final start = card(tester);
      var longest = 0.0, last = start;
      await tester.pumpWidget(to);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = card(tester);
        longest = longest < (now - last).distance
            ? (now - last).distance
            : longest;
        last = now;
      }
      return (longest, (last - start).distance);
    }

    testWidgets('the spotlight stays round a target that scrolls', (
      tester,
    ) async {
      await tester.pumpWidget(tour(0));
      await tester.pumpAndSettle();
      for (final to in [30.0, 60.0, 100.0]) {
        scroll.jumpTo(to);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(hole!.center, tester.getCenter(find.byKey(top)));
      }
    });

    testWidgets('the card goes over to another side, and to the middle where '
        'a step has no target', (tester) async {
      await tester.pumpWidget(tour(0));
      await tester.pumpAndSettle();
      for (final step in [1, 2, 0]) {
        final (longest, whole) = await way(tester, tour(step));
        expect(whole, greaterThan(60), reason: 'step $step');
        expect(longest, lessThan(whole / 5), reason: 'step $step');
      }
    });

    testWidgets('a step that comes on the way sets out from there', (
      tester,
    ) async {
      await tester.pumpWidget(tour(0));
      await tester.pumpAndSettle();
      await tester.pumpWidget(tour(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      final (longest, _) = await way(tester, tour(0));
      expect(longest, lessThan(80));
    });

    testWidgets('with Reduce Motion they are there at once', (tester) async {
      await tester.pumpWidget(tour(0, reduceMotion: true));
      await tester.pumpAndSettle();
      await tester.pumpWidget(tour(1, reduceMotion: true));
      await tester.pump();
      await tester.pump();
      final at = card(tester);
      expect(hole!.center, tester.getCenter(find.byKey(bottom)));
      await tester.pumpAndSettle();
      expect(card(tester), at);
    });
  });

  group('it fades:', () {
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byType(RawTourBarrier),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    testWidgets('ended, it goes out as it stood, and the screen is free at '
        'once', (tester) async {
      await tester.pumpWidget(harness(const _Host()));
      _host(tester).start.requestFocus();
      await tester.pump();
      await _startAt(tester, 0);
      expect(opacity(tester), 1);
      final hole = tester
          .widget<RawTourBarrier>(find.byType(RawTourBarrier))
          .hole;
      final card = tester.getRect(find.text('Step 1 of 3'));
      _host(tester).setStep(null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 60));
      expect(opacity(tester), inExclusiveRange(0, 1));
      expect(tester.getRect(find.text('Step 1 of 3')), card);
      expect(
        tester.widget<RawTourBarrier>(find.byType(RawTourBarrier)).hole,
        hole,
      );
      expect(_host(tester).start.hasFocus, isTrue);
      expect(find.semantics.byLabel('Save'), findsOne);
      expect(find.semantics.byLabel(RegExp('Step 1')), findsNothing);
      await tester.tap(find.byKey(_search));
      expect(_host(tester).pressed, 1);
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 3'), findsNothing);
    });

    testWidgets('begun again on its way out, it comes back, and the focus goes '
        'back in the end', (tester) async {
      await tester.pumpWidget(harness(const _Host()));
      _host(tester).start.requestFocus();
      await tester.pump();
      await _startAt(tester, 0);
      _host(tester).setStep(null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await _startAt(tester, 1);
      expect(opacity(tester), 1);
      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(_focusedLabel(), isNotNull);
      await _startAt(tester, 0);
      _host(tester).setStep(null);
      await tester.pumpAndSettle();
      expect(find.byType(RawTourBarrier), findsNothing);
      expect(_host(tester).start.hasFocus, isTrue);
    });

    testWidgets('with motion off, and in a tab that gets hidden, it goes at '
        'once', (tester) async {
      Widget page({bool shown = true, bool off = false}) => harness(
        RawMotionScope(
          mode: off ? RawMotionMode.off : RawMotionMode.full,
          child: Visibility(
            visible: shown,
            maintainState: true,
            child: const _Host(),
          ),
        ),
      );
      await tester.pumpWidget(page(off: true));
      _host(tester).setStep(0);
      await tester.pump();
      await tester.pump();
      expect(opacity(tester), 1);
      _host(tester).setStep(null);
      await tester.pump();
      await tester.pump();
      expect(find.byType(RawTourBarrier), findsNothing);

      await tester.pumpWidget(page());
      await _startAt(tester, 0);
      _host(tester).setStep(null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(RawTourBarrier), findsOneWidget);
      await tester.pumpWidget(page(shown: false));
      await tester.pump();
      expect(find.byType(RawTourBarrier), findsNothing);
    });
  });

  testWidgets('on a motion of its own, the barrier fades and the card is the '
      'builder\'s to move', (tester) async {
    late Animation<double> animation;
    Widget tour(int? step, RawMotion? motion) => harness(
      RawTour(
        steps: const [RawTourStep(), RawTourStep()],
        step: step,
        onStepChanged: (_) {},
        motion: motion,
        cardBuilder: (context, details) {
          animation = details.animation;
          return Text('card ${details.step}');
        },
        child: const SizedBox.expand(),
      ),
    );
    final fades = find.ancestor(
      of: find.textContaining('card'),
      matching: find.byType(FadeTransition),
    );
    const slow = RawMotion.timed(duration: Duration(milliseconds: 400));
    await tester.pumpWidget(tour(0, slow));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    expect(animation.value, inExclusiveRange(0, 1));
    expect(animation.status, AnimationStatus.forward);
    expect(fades, findsNothing);
    final barrier = tester.widget<FadeTransition>(
      find.ancestor(
        of: find.byType(RawTourBarrier),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(barrier.opacity, same(animation));
    await tester.pumpAndSettle();
    expect(animation.value, 1);
    // From step to step it is there.
    await tester.pumpWidget(tour(1, slow));
    await tester.pump();
    expect(animation.value, 1);
    expect(animation.status, AnimationStatus.completed);
    await tester.pumpWidget(tour(null, slow));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(animation.status, AnimationStatus.reverse);
    expect(find.text('card 1'), findsOne);
    await tester.pumpAndSettle();
    expect(find.text('card 1'), findsNothing);

    // None: there at once, and gone.
    await tester.pumpWidget(tour(0, RawMotion.none));
    await tester.pump();
    expect(animation.value, 1);
    await tester.pumpWidget(tour(null, RawMotion.none));
    await tester.pump();
    expect(find.text('card 0'), findsNothing);

    // Without a motion the card fades with the barrier.
    await tester.pumpWidget(tour(0, null));
    await tester.pump();
    expect(fades, findsOne);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('it is gone once its card has moved and its barrier has faded', (
    tester,
  ) async {
    late Animation<double> animation;
    Widget tour(int? step) => harness(
      RawTour(
        steps: const [RawTourStep()],
        step: step,
        onStepChanged: (_) {},
        motion: const RawMotion.spring(dampingRatio: 1, stiffness: 800),
        cardBuilder: (context, details) {
          animation = details.animation;
          return AnimatedBuilder(
            animation: animation,
            child: const Text('card'),
            builder: (context, child) => Transform.translate(
              offset: Offset(0, 6 - 6 * animation.value),
              child: child,
            ),
          );
        },
        child: const SizedBox.expand(),
      ),
    );
    await tester.pumpWidget(tour(0));
    await tester.pumpAndSettle();
    await tester.pumpWidget(tour(null));
    await tester.pump();
    var ms = 0, left = 1.0;
    for (; find.text('card').evaluate().isNotEmpty && ms < 1000; ms += 10) {
      left = animation.value;
      await tester.pump(const Duration(milliseconds: 10));
    }
    // Its spring comes to rest after 350.
    expect(ms, lessThan(240));
    expect(left, lessThan(0.03));
  });

  testWidgets('it ends by a close motion of its own, and without one as it '
      'came', (tester) async {
    Widget tour(int? step, RawMotion? closeMotion) => harness(
      RawTour(
        steps: const [RawTourStep()],
        step: step,
        onStepChanged: (_) {},
        motion: const RawMotion.timed(
          duration: Duration(milliseconds: 400),
          curve: Curves.linear,
          exact: true,
        ),
        closeMotion: closeMotion,
        cardBuilder: (context, details) => const Text('card'),
        child: const SizedBox.expand(),
      ),
    );
    Future<int> goesIn(RawMotion? closeMotion) async {
      await tester.pumpWidget(tour(0, closeMotion));
      await tester.pumpAndSettle();
      expect(find.text('card'), findsOne);
      await tester.pumpWidget(tour(null, closeMotion));
      await tester.pump();
      var ms = 0;
      for (; find.text('card').evaluate().isNotEmpty && ms < 1000; ms += 10) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      return ms;
    }

    expect(await goesIn(null), inInclusiveRange(380, 430));
    expect(
      await goesIn(
        const RawMotion.timed(
          duration: Duration(milliseconds: 100),
          curve: Curves.linear,
          exact: true,
        ),
      ),
      inInclusiveRange(90, 130),
    );
    expect(await goesIn(RawMotion.none), 0);
  });

  testWidgets('under reduced motion it is a short fade, whatever its motion', (
    tester,
  ) async {
    late Animation<double> animation;
    Widget tour(int? step) => harness(
      RawMotionScope(
        mode: RawMotionMode.reduced,
        child: RawTour(
          steps: const [RawTourStep()],
          step: step,
          onStepChanged: (_) {},
          motion: const RawMotion.spring(dampingRatio: 0.7, stiffness: 300),
          cardBuilder: (context, details) {
            animation = details.animation;
            return const Text('card');
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpWidget(tour(0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(animation.value, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 120));
    expect(animation.value, 1);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(tour(null));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.text('card'), findsNothing);
  });
}
