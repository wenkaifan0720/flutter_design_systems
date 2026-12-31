// MinimalTour on ui_core's RawTour: the walk, the keys, focus, the flip,
// right to left, semantics, 200% text and Reduce Motion.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTourBarrier;

import 'new_parts_b3_test.dart' show host;

final _search = GlobalKey();
final _add = GlobalKey();
final _startFocus = FocusNode();
final _searchFocus = FocusNode();
final _addFocus = FocusNode();

class _Screen extends StatefulWidget {
  const _Screen({this.reduceMotion = false});

  final bool reduceMotion;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  int? step;
  int finished = 0;
  int skipped = 0;

  void start([int at = 0]) => setState(() => step = at);

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(disableAnimations: widget.reduceMotion),
    child: MinimalTour(
      steps: const [
        MinimalTourStep(
          target: null,
          title: 'Search',
          description: Text('Find any task by its words.'),
        ),
        MinimalTourStep(
          target: null,
          title: 'New task',
          description: Text('Add a task to the list.'),
        ),
        MinimalTourStep(
          title: 'All set',
          description: Text('Take the tour again from Help.'),
        ),
      ].withTargets(),
      step: step,
      onStepChanged: (s) => setState(() => step = s),
      onFinish: () => finished++,
      onSkip: () => skipped++,
      child: SizedBox(
        height: 540,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                MinimalButton(
                  key: _search,
                  focusNode: _searchFocus,
                  variant: MinimalButtonVariant.secondary,
                  onPressed: () {},
                  child: const Text('Find'),
                ),
                MinimalButton(
                  key: null,
                  focusNode: _startFocus,
                  variant: MinimalButtonVariant.secondary,
                  onPressed: start,
                  child: const Text('Take the tour'),
                ),
              ],
            ),
            const Spacer(),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: MinimalButton(
                key: _add,
                focusNode: _addFocus,
                variant: MinimalButtonVariant.secondary,
                onPressed: () {},
                child: const Text('Add'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

extension on List<MinimalTourStep> {
  List<MinimalTourStep> withTargets() => [
    for (final (i, s) in indexed)
      MinimalTourStep(
        target: switch (i) {
          0 => _search,
          1 => _add,
          _ => null,
        },
        title: s.title,
        description: s.description,
      ),
  ];
}

// A button's words, in whatever case the look sets them.
Finder _text(String s) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      (w.data ?? w.textSpan?.toPlainText())?.toLowerCase() == s.toLowerCase(),
  description: 'text "$s" in any case',
);

_ScreenState _screen(WidgetTester tester) =>
    tester.state<_ScreenState>(find.byType(_Screen));

Future<void> _open(WidgetTester tester, {int at = 0}) async {
  _screen(tester).start(at);
  await tester.pumpAndSettle();
}

void main() {
  tearDownAll(() {
    _startFocus.dispose();
    _searchFocus.dispose();
    _addFocus.dispose();
  });
  testWidgets('Next, Back and Done walk it; Skip shows until the last', (
    tester,
  ) async {
    await tester.pumpWidget(host(const _Screen()));
    await _open(tester);
    expect(_screen(tester).step, 0);
    expect(_text('Back'), findsNothing);
    await tester.tap(_text('Next'));
    await tester.pumpAndSettle();
    expect(_screen(tester).step, 1);
    await tester.tap(_text('Back'));
    await tester.pumpAndSettle();
    expect(_screen(tester).step, 0);
    await tester.tap(_text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(_text('Next'));
    await tester.pumpAndSettle();
    expect(_screen(tester).step, 2);
    expect(_text('Skip'), findsNothing);
    await tester.tap(_text('Done'));
    await tester.pumpAndSettle();
    expect(_screen(tester).finished, 1);
    expect(_screen(tester).step, isNull);
  });

  testWidgets('focus goes to Next and stays as Back comes; Escape skips and '
      'focus returns', (tester) async {
    await tester.pumpWidget(host(const _Screen()));
    _startFocus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_screen(tester).step, 0);
    expect(_startFocus.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_screen(tester).step, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_screen(tester).step, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_screen(tester).skipped, 1);
    expect(_screen(tester).step, isNull);
    expect(_startFocus.hasFocus, isTrue);
  });

  testWidgets('Tab stays inside the card', (tester) async {
    await tester.pumpWidget(host(const _Screen()));
    await _open(tester, at: 1);
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNotNull);
      expect(_startFocus.hasFocus, isFalse);
      expect(_searchFocus.hasFocus, isFalse);
      expect(_addFocus.hasFocus, isFalse);
    }
  });

  testWidgets('by a target at the foot, the card stands above it', (
    tester,
  ) async {
    await tester.pumpWidget(host(const _Screen()));
    await _open(tester);
    final target = tester.getRect(find.byKey(_search));
    expect(tester.getRect(_text('Next')).top, greaterThan(target.bottom));
    await _open(tester, at: 1);
    final foot = tester.getRect(find.byKey(_add));
    expect(tester.getRect(_text('Next')).bottom, lessThan(foot.top));
  });

  testWidgets('right to left, Skip stands at the right and Next at the left', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(host(const _Screen(), direction: direction));
      await _open(tester);
      final skip = tester.getRect(_text('Skip')).center.dx;
      final next = tester.getRect(_text('Next')).center.dx;
      expect(skip < next, direction == TextDirection.ltr, reason: '$direction');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the screen behind is hidden from a screen reader; the card is '
      'a route named by its step', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(const _Screen()));
    expect(find.semantics.byLabel('Take the tour'), findsOne);
    await _open(tester);
    expect(find.semantics.byLabel('Take the tour'), findsNothing);
    final card = tester
        .getSemantics(find.bySemanticsLabel('Search, Step 1 of 3'))
        .getSemanticsData();
    expect(card.flagsCollection.scopesRoute, isTrue);
    expect(card.flagsCollection.namesRoute, isTrue);
    handle.dispose();
  });

  testWidgets('200% text, day and night: the card stays on the screen', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      for (final at in [0, 1, 2]) {
        await tester.pumpWidget(
          host(const _Screen(), scale: 2, brightness: brightness),
        );
        await _open(tester, at: at);
        expect(tester.takeException(), isNull);
        final next = tester.getRect(_text(at == 2 ? 'Done' : 'Next'));
        expect(next.left, greaterThanOrEqualTo(0));
        expect(next.right, lessThanOrEqualTo(800));
        expect(next.bottom, lessThanOrEqualTo(600));
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('a step glides; under Reduce Motion it moves at once', (
    tester,
  ) async {
    Future<Rect> holeAfterOneFrame({required bool reduce}) async {
      await tester.pumpWidget(host(_Screen(reduceMotion: reduce)));
      await _open(tester);
      _screen(tester).start(1);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final hole = tester
          .widget<RawTourBarrier>(find.byType(RawTourBarrier))
          .hole!;
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      return hole;
    }

    await tester.pumpWidget(host(const _Screen()));
    await _open(tester, at: 1);
    final target = tester
        .widget<RawTourBarrier>(find.byType(RawTourBarrier))
        .hole!;
    await tester.pumpWidget(const SizedBox());
    expect(await holeAfterOneFrame(reduce: false), isNot(target));
    expect(await holeAfterOneFrame(reduce: true), target);
  });
}
