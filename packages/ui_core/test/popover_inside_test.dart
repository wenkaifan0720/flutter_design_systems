// What is in an open popover: a popover of its own, a list, a key still held
// from the press that opened it, and the toolbar round its button.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _button(String label, VoidCallback? onPressed, {FocusNode? node}) =>
    RawButton(
      focusNode: node,
      onPressed: onPressed,
      minimumSize: const Size(80, 40),
      builder: (context, states, _) => Text(label),
    );

// Whether the control that shows [label] has the focus.
bool _focused(WidgetTester tester, String label) {
  final button = find.ancestor(
    of: find.text(label),
    matching: find.byType(RawButton),
  );
  return FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<State<RawButton>>() ==
      tester.state(button);
}

void main() {
  Widget inner({RawOpenChangeRequestCallback? asked}) => RawPopover(
    onOpenChangeRequested: asked,
    anchorBuilder: (context, anchor) => _button('Sort', anchor.toggle),
    overlayBuilder: (context, info) =>
        const SizedBox(width: 120, height: 100, child: Text('By name')),
  );

  Widget outer(Widget inside, {bool hover = false}) => harness(
    Align(
      alignment: Alignment.topLeft,
      child: RawPopover(
        trigger: hover ? RawPopoverTrigger.hover : RawPopoverTrigger.press,
        focusOnOpen: !hover,
        anchorBuilder: (context, anchor) =>
            _button('Filter', hover ? () {} : anchor.toggle),
        overlayBuilder: (context, info) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 200, height: 150, child: Text('Title')),
            inside,
          ],
        ),
      ),
    ),
  );

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label), warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  testWidgets('a press beside a popover, in the one it is in, closes the inner '
      'one alone', (tester) async {
    final reasons = <RawOpenChangeReason>[];
    await tester.pumpWidget(
      outer(
        inner(
          asked: (request) {
            if (!request.open) reasons.add(request.reason);
            return true;
          },
        ),
      ),
    );
    await tap(tester, 'Filter');
    await tap(tester, 'Sort');
    expect(find.text('By name'), findsOne);
    await tap(tester, 'By name');
    expect(find.text('By name'), findsOne, reason: 'a press in it');
    await tap(tester, 'Title');
    expect(find.text('By name'), findsNothing);
    expect(find.text('Title'), findsOne);
    expect(reasons, [RawOpenChangeReason.outsidePress]);
    // Its own button still closes it, once.
    await tap(tester, 'Sort');
    await tap(tester, 'Sort');
    expect(find.text('By name'), findsNothing);
    expect(reasons.last, RawOpenChangeReason.anchor);
  });

  // A mouse region with `opaque: false` says that nothing in it was hit, as
  // what shows a tooltip has one, or what lights up under the pointer.
  for (final consumes in [false, true]) {
    testWidgets('a finger on a button that a mouse region lies round presses '
        'it, and nothing under the popover'
        '${consumes ? ', with consumeOutsideTaps' : ''}', (tester) async {
      var page = 0, presses = 0;
      final reasons = <RawOpenChangeReason>[];
      await tester.pumpWidget(
        harness(
          Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => page++,
            child: Align(
              alignment: Alignment.topLeft,
              child: RawPopover(
                consumeOutsideTaps: consumes,
                onOpenChangeRequested: (request) {
                  reasons.add(request.reason);
                  return true;
                },
                anchorBuilder: (context, anchor) => MouseRegion(
                  opaque: false,
                  child: _button('Filter', anchor.toggle),
                ),
                overlayBuilder: (context, info) => Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: MouseRegion(
                    opaque: false,
                    child: _button('Done', () => presses++),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tap(tester, 'Filter');
      page = 0;
      await tap(tester, 'Done');
      expect(presses, 1);
      expect(page, 0);
      expect(find.text('Done'), findsOne);
      // Its button closes it, and doesn't open it again.
      await tap(tester, 'Filter');
      expect(find.text('Done'), findsNothing);
      expect(reasons, [RawOpenChangeReason.anchor, RawOpenChangeReason.anchor]);
    });
  }

  testWidgets('a press where a popover only listens is a press beside it', (
    tester,
  ) async {
    await tester.pumpWidget(
      outer(
        const MouseRegion(
          opaque: false,
          child: Listener(
            behavior: HitTestBehavior.translucent,
            child: SizedBox(key: Key('room'), width: 200, height: 50),
          ),
        ),
      ),
    );
    await tap(tester, 'Filter');
    await tester.tapAt(tester.getCenter(find.byKey(const Key('room'))));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
  });

  testWidgets(
    'Command-Period closes the innermost one on a Mac and an iPad, and nowhere '
    'else, from the button too',
    (tester) async {
      final apple = switch (defaultTargetPlatform) {
        TargetPlatform.macOS || TargetPlatform.iOS => true,
        _ => false,
      };
      Future<void> cancel() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.period);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(outer(inner()));
      await tap(tester, 'Filter');
      await tap(tester, 'Sort');
      await cancel();
      expect(find.text('By name'), apple ? findsNothing : findsOne);
      expect(find.text('Title'), findsOne);
      if (!apple) return;
      await cancel();
      expect(find.text('Title'), findsNothing);
    },
    variant: TargetPlatformVariant.all(),
  );

  group('a hover card', () {
    late TestGesture mouse;

    Future<void> show(WidgetTester tester, Widget inside) async {
      await tester.pumpWidget(outer(inside, hover: true));
      mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(700, 500));
      await mouse.moveTo(tester.getCenter(find.text('Filter')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsOne);
    }

    testWidgets('stays while the mouse is on a popover from inside it', (
      tester,
    ) async {
      await show(tester, inner());
      final sort = tester.getCenter(find.text('Sort'));
      await mouse.moveTo(sort);
      await mouse.down(sort);
      await mouse.up();
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(find.text('By name')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('By name'), findsOne);
      // Closed, with the mouse off the card: the card goes too.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('By name'), findsNothing);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsNothing);
    });

    testWidgets('Escape closes one a mouse opened, before the page hears it', (
      tester,
    ) async {
      var heard = 0;
      await show(tester, const SizedBox());
      KeyEventResult listen(KeyEvent event) {
        if (event is KeyDownEvent) heard++;
        return KeyEventResult.ignored;
      }

      FocusManager.instance.addLateKeyEventHandler(listen);
      addTearDown(
        () => FocusManager.instance.removeLateKeyEventHandler(listen),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsNothing);
      expect(heard, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(heard, 1, reason: 'with no card, the key is the page\'s');
    });

    testWidgets('a screen reader opens it with an action on its anchor', (
      tester,
    ) async {
      await tester.pumpWidget(outer(const SizedBox(), hover: true));
      final node = tester.getSemantics(find.text('Filter'));
      final data = node.getSemanticsData();
      expect(data.label, 'Filter');
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      final action = CustomSemanticsAction.getAction(
        data.customSemanticsActionIds!.single,
      )!;
      expect(action.label, 'Show more');
      semanticsOwner().performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(action),
      );
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsOne);
    });
  });

  testWidgets('its animation says that it closes', (tester) async {
    Animation<double>? animation;
    final menu = MenuController();
    await tester.pumpWidget(
      harness(
        Center(
          child: RawPopover(
            controller: menu,
            anchorBuilder: (context, anchor) => const Text('anchor'),
            overlayBuilder: (context, info) {
              animation = info.animation;
              return const Text('surface');
            },
          ),
        ),
      ),
    );
    menu.open();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(animation!.status, AnimationStatus.forward);
    await tester.pumpAndSettle();
    expect(animation!.status, AnimationStatus.completed);
    menu.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(animation!.status, AnimationStatus.reverse);
    expect(find.text('surface'), findsOne);
    await tester.pumpAndSettle();
    expect(find.text('surface'), findsNothing);
  });

  testWidgets(
    'a list in it is not the page\'s: Page Down finds one to scroll',
    (tester) async {
      await tester.pumpWidget(
        harness(
          Column(
            children: [
              RawPopover(
                arrowKeyNavigation: true,
                anchorBuilder: (context, anchor) =>
                    _button('Open', anchor.toggle),
                overlayBuilder: (context, info) => SizedBox(
                  width: 200,
                  height: 100,
                  child: ListView(
                    children: [
                      for (var i = 0; i < 20; i++) _button('Item $i', () {}),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [for (var i = 0; i < 99; i++) Text('Row $i')],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('${key.keyLabel} held since it opened presses nothing in it; '
        'pressed anew it does', (tester) async {
      var presses = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        harness(
          Center(
            child: RawPopover(
              anchorBuilder: (context, anchor) =>
                  _button('Open', anchor.toggle, node: node),
              overlayBuilder: (context, info) =>
                  _button('Delete', () => presses++),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(key);
      await tester.pumpAndSettle();
      expect(_focused(tester, 'Delete'), isTrue);
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyRepeatEvent(key);
        await tester.pump(const Duration(milliseconds: 33));
      }
      expect(presses, 0);
      await tester.sendKeyUpEvent(key);
      await tester.sendKeyEvent(key);
      expect(presses, 1);
    });
  }

  testWidgets('Tab goes through one whose button is in a toolbar, and the '
      'toolbar stays one stop', (tester) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: RawToolbar(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _button('Pen', () {}),
                RawPopover(
                  anchorBuilder: (context, anchor) =>
                      _button('More', anchor.toggle),
                  overlayBuilder: (context, info) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_button('A', () {}), _button('B', () {})],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.tab);
    await press(LogicalKeyboardKey.arrowRight);
    expect(_focused(tester, 'More'), isTrue);
    await press(LogicalKeyboardKey.enter);
    expect(_focused(tester, 'A'), isTrue);
    await press(LogicalKeyboardKey.tab);
    expect(_focused(tester, 'B'), isTrue);
    await press(LogicalKeyboardKey.tab);
    expect(_focused(tester, 'A'), isTrue, reason: 'round in it');
    await press(LogicalKeyboardKey.escape);
    expect(_focused(tester, 'More'), isTrue);
    await press(LogicalKeyboardKey.arrowLeft);
    expect(_focused(tester, 'Pen'), isTrue);
  });
}
