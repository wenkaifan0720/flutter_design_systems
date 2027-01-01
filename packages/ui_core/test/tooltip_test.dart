import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderCustomPaint;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _tip = ValueKey('tip');

void main() {
  group('RawTooltipFocusTrigger', () {
    late FocusNode before;
    late FocusNode save;
    late FocusNode after;

    setUp(() {
      before = FocusNode(debugLabel: 'before');
      save = FocusNode(debugLabel: 'save');
      after = FocusNode(debugLabel: 'after');
    });

    tearDown(() {
      before.dispose();
      save.dispose();
      after.dispose();
    });

    Widget focusable(FocusNode node, String label) => GestureDetector(
      onTap: node.requestFocus,
      child: Focus(
        focusNode: node,
        child: SizedBox(width: 80, height: 40, child: Text(label)),
      ),
    );

    Widget app({bool fix = true}) {
      final control = focusable(save, 'Save');
      return harness(
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              focusable(before, 'Before'),
              RawTooltip(
                semanticsTooltip: 'Save the report',
                tooltipBuilder: (context, animation) =>
                    const Text('Save the report', key: _tip),
                child: fix ? RawTooltipFocusTrigger(child: control) : control,
              ),
              focusable(after, 'After'),
            ],
          ),
        ),
      );
    }

    Future<void> tab(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }

    testWidgets('a press goes where it went without it: to what is round the '
        'control, not to what lies behind it', (tester) async {
      var round = 0, behind = 0;
      await tester.pumpWidget(
        harness(
          Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) => behind++,
                ),
              ),
              Center(
                child: Listener(
                  onPointerDown: (_) => round++,
                  child: RawTooltipFocusTrigger(child: focusable(save, 'Save')),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      expect((round, behind), (1, 0));
    });

    testWidgets('the keys\' focus shows the tip at once; the focus leaving '
        'hides it', (tester) async {
      await tester.pumpWidget(app());
      before.requestFocus();
      await tester.pump();
      await tab(tester);
      expect(save.hasPrimaryFocus, isTrue);
      expect(find.byKey(_tip), findsOneWidget);
      await tab(tester);
      expect(after.hasPrimaryFocus, isTrue);
      expect(find.byKey(_tip), findsNothing);
    });

    testWidgets('without it, Flutter\'s RawTooltip shows nothing on the '
        'keys\' focus', (tester) async {
      await tester.pumpWidget(app(fix: false));
      before.requestFocus();
      await tester.pump();
      await tab(tester);
      expect(save.hasPrimaryFocus, isTrue);
      expect(find.byKey(_tip), findsNothing);
    });

    testWidgets('a tap\'s focus shows nothing', (tester) async {
      await tester.pumpWidget(app());
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(save.hasPrimaryFocus, isTrue);
      expect(find.byKey(_tip), findsNothing);
    });

    testWidgets('Escape hides the tip the focus showed, and the focus stays', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      before.requestFocus();
      await tester.pump();
      await tab(tester);
      expect(find.byKey(_tip), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(_tip), findsNothing);
      expect(save.hasPrimaryFocus, isTrue);
    });

    testWidgets('a tip a pointer holds up stays when the focus leaves', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(find.text('Save')));
      await tester.pumpAndSettle();
      expect(find.byKey(_tip), findsOneWidget);
      before.requestFocus();
      await tester.pump();
      await tab(tester);
      await tab(tester);
      expect(after.hasPrimaryFocus, isTrue);
      expect(find.byKey(_tip), findsOneWidget);
    });

    // Two tipped controls side by side: Save, then Share, each tip below its
    // own control, clear of the other.
    Widget pair() {
      Widget tipped(FocusNode node, String label, String tip) => RawTooltip(
        semanticsTooltip: tip,
        tooltipBuilder: (context, animation) => Text(tip, key: ValueKey(tip)),
        child: RawTooltipFocusTrigger(child: focusable(node, label)),
      );
      return harness(
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 160,
            children: [
              focusable(before, 'Before'),
              tipped(save, 'Save', 'Save the report'),
              tipped(after, 'Share', 'Share the report'),
            ],
          ),
        ),
      );
    }

    testWidgets('a Tab from one tipped control to the next shows the next '
        'one\'s tip, and hides the first\'s', (tester) async {
      await tester.pumpWidget(pair());
      before.requestFocus();
      await tester.pump();
      await tab(tester);
      expect(save.hasPrimaryFocus, isTrue);
      expect(find.byKey(const ValueKey('Save the report')), findsOneWidget);
      await tab(tester);
      expect(after.hasPrimaryFocus, isTrue);
      expect(find.byKey(const ValueKey('Share the report')), findsOneWidget);
      expect(find.byKey(const ValueKey('Save the report')), findsNothing);
      // And back, with Shift-Tab.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tab(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      expect(save.hasPrimaryFocus, isTrue);
      expect(find.byKey(const ValueKey('Save the report')), findsOneWidget);
      expect(find.byKey(const ValueKey('Share the report')), findsNothing);
    });

    testWidgets('with a pointer resting on the next tipped control, a Tab '
        'onto it from the first still shows its tip', (tester) async {
      await tester.pumpWidget(pair());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(find.text('Share')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('Share the report')), findsOneWidget);
      before.requestFocus();
      await tester.pump();
      await tab(tester);
      expect(save.hasPrimaryFocus, isTrue);
      expect(find.byKey(const ValueKey('Save the report')), findsOneWidget);
      // Save's tip goes as the focus leaves it, and RawTooltip hides every tip
      // with it, the one the pointer holds up too; Share's shows again for
      // the focus it took.
      await tab(tester);
      expect(after.hasPrimaryFocus, isTrue);
      expect(find.byKey(const ValueKey('Share the report')), findsOneWidget);
      expect(find.byKey(const ValueKey('Save the report')), findsNothing);
    });
  });

  group('RawTooltipPlacement', () {
    Widget app(
      Alignment where, {
      RawPopoverPlacement placement = RawTooltipPlacement.defaultPlacement,
      TextDirection textDirection = TextDirection.ltr,
      Widget? tip,
    }) => harness(
      Align(
        alignment: where,
        child: RawTooltipPlacement(
          placement: placement,
          builder: (context, positionDelegate) => RawTooltip(
            semanticsTooltip: 'Save the report',
            positionDelegate: positionDelegate,
            triggerMode: TooltipTriggerMode.tap,
            tooltipBuilder: (context, animation) => SizedBox(
              key: _tip,
              width: 120,
              height: 24,
              child:
                  tip ?? Text('${RawTooltipPlacement.sideOf(context)?.name}'),
            ),
            child: const SizedBox(width: 80, height: 40, child: Text('Save')),
          ),
        ),
      ),
      textDirection: textDirection,
    );

    Future<void> show(WidgetTester tester) async {
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    testWidgets('above the control, centred, 4 px from it, and the tip is '
        'told so', (tester) async {
      await tester.pumpWidget(app(Alignment.center));
      await show(tester);
      final control = tester.getRect(find.text('Save'));
      final tip = tester.getRect(find.byKey(_tip));
      expect(tip.bottom, control.top - 4);
      expect(tip.center.dx, control.center.dx);
      expect(find.text('above'), findsOneWidget);
    });

    testWidgets('below where there is no room above, and the tip is told so', (
      tester,
    ) async {
      await tester.pumpWidget(app(Alignment.topCenter));
      await show(tester);
      final control = tester.getRect(find.text('Save'));
      final tip = tester.getRect(find.byKey(_tip));
      expect(tip.top, control.bottom + 4);
      expect(find.text('below'), findsOneWidget);
    });

    testWidgets('kept 8 px clear of the screen\'s edge', (tester) async {
      await tester.pumpWidget(app(Alignment.centerLeft));
      await show(tester);
      expect(tester.getRect(find.byKey(_tip)).left, 8);
    });

    testWidgets('a side of its own: the control\'s end, which is its left '
        'right to left', (tester) async {
      const end = RawPopoverPlacement(
        side: RawPopoverSide.end,
        align: RawPopoverAlign.center,
        matchAnchorWidth: false,
      );
      await tester.pumpWidget(
        app(Alignment.center, placement: end, textDirection: TextDirection.rtl),
      );
      await show(tester);
      final control = tester.getRect(find.text('Save'));
      final tip = tester.getRect(find.byKey(_tip));
      expect(tip.right, lessThanOrEqualTo(control.left));
      expect(find.text('end'), findsOneWidget);
    });

    for (final textDirection in TextDirection.values) {
      testWidgets('its arrow has the control\'s middle in the frame the tip is '
          'first painted, shifted or not, ${textDirection.name}', (
        tester,
      ) async {
        for (final where in [
          Alignment.center,
          Alignment.centerLeft,
          Alignment.centerRight,
          Alignment.topRight,
        ]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            app(where, textDirection: textDirection, tip: const _Arrow()),
          );
          await tester.tap(find.text('Save'));
          await tester.pump();
          await tester.pump();
          final painted = tester.renderObject<RenderCustomPaint>(
            find.byKey(_arrow),
          );
          final middle =
              tester.getCenter(find.text('Save')) -
              tester.getTopLeft(find.byKey(_tip));
          expect((painted.painter! as _ArrowPainter).painted, middle);
          await tester.pumpAndSettle();
          expect((painted.painter! as _ArrowPainter).painted, middle);
        }
      });
    }

    testWidgets('the tip is told nothing outside a RawTooltipPlacement', (
      tester,
    ) async {
      ValueListenable<Offset?>? anchor = const AlwaysStoppedAnimation(null);
      RawPopoverSide? side = RawPopoverSide.below;
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) {
              side = RawTooltipPlacement.sideOf(context);
              anchor = RawTooltipPlacement.anchorOf(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(side, isNull);
      expect(anchor, isNull);
    });
  });

  // Two controls one under the other. The tip of the upper one opens below it,
  // over the lower one.
  group('RawTooltipContent', () {
    Widget app(String words) => harness(
      Center(
        child: RawTooltip(
          semanticsTooltip: words,
          triggerMode: TooltipTriggerMode.tap,
          animationStyle: const AnimationStyle(
            duration: Duration(milliseconds: 100),
            reverseDuration: Duration(milliseconds: 100),
          ),
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: Text(words, key: _tip),
          ),
          child: const SizedBox(width: 80, height: 40, child: Text('Key')),
        ),
      ),
    );

    testWidgets('keeps the words it had while it goes', (tester) async {
      await tester.pumpWidget(app('Pin'));
      await tester.tap(find.text('Key'));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);
      // While it stands it says what the control says.
      await tester.pumpWidget(app('Pinned'));
      expect(find.text('Pinned'), findsOneWidget);

      RawTooltip.dismissAllToolTips();
      await tester.pump();
      await tester.pumpWidget(app('Unpin'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Pinned'), findsOneWidget);
      expect(find.text('Unpin'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byKey(_tip), findsNothing);
    });

    testWidgets('has the new words when it comes back half way', (
      tester,
    ) async {
      await tester.pumpWidget(app('Pin'));
      await tester.tap(find.text('Key'));
      await tester.pumpAndSettle();
      RawTooltip.dismissAllToolTips();
      await tester.pump();
      await tester.pumpWidget(app('Unpin'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Pin'), findsOneWidget);
      tester
          .state<RawTooltipState>(find.byType(RawTooltip))
          .ensureTooltipVisible();
      await tester.pump();
      expect(find.text('Unpin'), findsOneWidget);
      RawTooltip.dismissAllToolTips();
      await tester.pumpAndSettle();
    });
  });

  group('A tip with ignorePointer', () {
    late List<String> pressed;
    late double scrolled;

    setUp(() {
      pressed = [];
      scrolled = 0;
    });

    Widget control(String name, {bool ignorePointer = true}) =>
        RawTooltipPlacement(
          placement: const RawPopoverPlacement(gap: 8, matchAnchorWidth: false),
          builder: (context, positionDelegate) => RawTooltip(
            semanticsTooltip: 'About $name',
            hoverDelay: const Duration(milliseconds: 500),
            positionDelegate: positionDelegate,
            ignorePointer: ignorePointer,
            tooltipBuilder: (context, animation) =>
                SizedBox(width: 120, height: 60, child: Text('About $name')),
            child: RawTooltipFocusTrigger(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => pressed.add(name),
                onPointerSignal: (signal) {
                  if (signal is! PointerScrollEvent) return;
                  scrolled += signal.scrollDelta.dy;
                },
                child: const SizedBox(width: 80, height: 40),
              ),
            ),
          ),
        );

    // [between] keeps the lower control from the tip's first pixels.
    Future<TestGesture> show(
      WidgetTester tester, {
      bool ignorePointer = true,
      double between = 24,
    }) async {
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                control('one', ignorePointer: ignorePointer),
                SizedBox(height: between),
                control('two'),
              ],
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(400, 500));
      await mouse.moveTo(const Offset(400, 20));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('About one'), findsOneWidget);
      return mouse;
    }

    Future<void> moveTo(
      WidgetTester tester,
      TestGesture mouse,
      Offset to,
    ) async {
      await mouse.moveTo(to);
      await tester.pump(const Duration(milliseconds: 16));
    }

    testWidgets('stays while the mouse is on it or on its way there, and goes '
        'when the mouse has left', (tester) async {
      final mouse = await show(tester);
      // In the gap, for longer than the tip waits.
      await moveTo(tester, mouse, const Offset(400, 44));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsOneWidget);
      await moveTo(tester, mouse, const Offset(400, 56));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsOneWidget);

      // Off it for a moment, and back.
      await moveTo(tester, mouse, const Offset(200, 56));
      await tester.pump(const Duration(milliseconds: 50));
      await moveTo(tester, mouse, const Offset(400, 56));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsOneWidget);

      await moveTo(tester, mouse, const Offset(200, 56));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('About one'), findsNothing);
      expect(find.text('About two'), findsNothing);
    });

    testWidgets('stays for a mouse that comes to it round a corner', (
      tester,
    ) async {
      final mouse = await show(tester);
      // Beside both for a moment.
      await moveTo(tester, mouse, const Offset(445, 30));
      await moveTo(tester, mouse, const Offset(445, 45));
      await moveTo(tester, mouse, const Offset(445, 60));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsOneWidget);
      await moveTo(tester, mouse, const Offset(600, 60));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('About one'), findsNothing);
    });

    testWidgets('goes when the mouse stays beside both', (tester) async {
      final mouse = await show(tester);
      await moveTo(tester, mouse, const Offset(445, 30));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('About one'), findsNothing);
      await moveTo(tester, mouse, const Offset(445, 60));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsNothing);
    });

    testWidgets('goes back to the control with the mouse', (tester) async {
      final mouse = await show(tester);
      await moveTo(tester, mouse, const Offset(400, 56));
      await moveTo(tester, mouse, const Offset(400, 20));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsOneWidget);
      await moveTo(tester, mouse, const Offset(400, 500));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('About one'), findsNothing);
    });

    testWidgets('leaves the control under it its tip', (tester) async {
      final mouse = await show(tester);
      await moveTo(tester, mouse, const Offset(400, 56));
      await moveTo(tester, mouse, const Offset(400, 80));
      expect(find.text('About two'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('About one'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About two'), findsOneWidget);
    });

    testWidgets('leaves the control under it a press and the wheel, and goes '
        'with the press', (tester) async {
      final mouse = await show(tester, between: 0);
      await mouse.moveTo(const Offset(400, 60));
      await tester.sendEventToBinding(
        const PointerScrollEvent(
          position: Offset(400, 60),
          scrollDelta: Offset(0, 30),
        ),
      );
      await mouse.down(const Offset(400, 60));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(pressed, ['two']);
      expect(scrolled, 30);
      expect(find.text('About one'), findsNothing);
    });

    testWidgets('takes both without ignorePointer', (tester) async {
      final mouse = await show(tester, ignorePointer: false, between: 0);
      await mouse.moveTo(const Offset(400, 60));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsOneWidget);
      await mouse.down(const Offset(400, 60));
      await mouse.up();
      expect(pressed, isEmpty);
      await mouse.moveTo(const Offset(400, 500));
      await tester.pumpAndSettle();
    });

    testWidgets('does not come where the mouse has only passed', (
      tester,
    ) async {
      final mouse = await show(tester);
      await moveTo(tester, mouse, const Offset(400, 500));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await moveTo(tester, mouse, const Offset(400, 20));
      await moveTo(tester, mouse, const Offset(400, 56));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('About one'), findsNothing);
    });

    testWidgets('may be taken away with the mouse on it', (tester) async {
      final mouse = await show(tester);
      await moveTo(tester, mouse, const Offset(400, 56));
      await tester.pumpWidget(harness(const SizedBox()));
      await moveTo(tester, mouse, const Offset(400, 58));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  });
}

const Key _arrow = Key('arrow');

// A tip's arrow, that keeps where it was painted last.
class _Arrow extends StatelessWidget {
  const _Arrow();

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: _arrow,
    painter: _ArrowPainter(RawTooltipPlacement.anchorOf(context)),
  );
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.anchor) : super(repaint: anchor);

  final ValueListenable<Offset?>? anchor;
  Offset? painted;

  @override
  void paint(Canvas canvas, Size size) => painted = anchor?.value;

  @override
  bool shouldRepaint(_ArrowPainter old) => old.anchor != anchor;
}
