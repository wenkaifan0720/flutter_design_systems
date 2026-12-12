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
}
