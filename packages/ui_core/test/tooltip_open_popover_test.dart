// A tooltip on a menu's own key: it stays down over the menu, also where a
// screen reader pressed the key and no pointer came down, and Escape then
// closes the menu at once.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _key = ValueKey<String>('key');

void main() {
  Widget tipped(Widget child) => RawTooltipPlacement(
    builder: (context, positionDelegate) => RawTooltip(
      semanticsTooltip: 'More',
      hoverDelay: const Duration(milliseconds: 500),
      positionDelegate: positionDelegate,
      tooltipBuilder: (context, animation) => const Text('tip'),
      child: RawTooltipFocusTrigger(child: child),
    ),
  );

  Widget key(VoidCallback onPressed) => RawButton(
    key: _key,
    semanticLabel: 'More',
    onPressed: onPressed,
    builder: (context, states, _) => const SizedBox.square(dimension: 48),
  );

  Widget menu() => harness(
    Center(
      child: RawPopover(
        anchorBuilder: (context, anchor) => tipped(key(anchor.toggle)),
        overlayBuilder: (context, info) => const Text('Delete'),
      ),
    ),
  );

  Future<TestGesture> hover(WidgetTester tester, Duration rest) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byKey(_key)));
    await tester.pump(rest);
    await tester.pump(const Duration(milliseconds: 200));
    return mouse;
  }

  // As a screen reader does, and on the web a click with the semantics on.
  void press(WidgetTester tester) => tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      type: SemanticsAction.tap,
      viewId: tester.view.viewId,
      nodeId: tester.getSemantics(find.byKey(_key)).id,
    ),
  );

  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> menuAlone(WidgetTester tester) async {
    await wait(tester);
    expect(find.text('Delete'), findsOne);
    expect(find.text('tip'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester);
    expect(find.text('Delete'), findsNothing);
  }

  testWidgets('a tip under a resting mouse goes as a press opens the menu', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(menu());
    await hover(tester, const Duration(milliseconds: 500));
    expect(find.text('tip'), findsOne);
    press(tester);
    await menuAlone(tester);
    semantics.dispose();
  });

  testWidgets('a tip on its way does not come over the menu', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(menu());
    await hover(tester, const Duration(milliseconds: 50));
    expect(find.text('tip'), findsNothing);
    press(tester);
    await menuAlone(tester);
    semantics.dispose();
  });

  testWidgets('a mouse that comes back to the key of an open menu brings no '
      'tip', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(menu());
    final mouse = await hover(tester, const Duration(milliseconds: 500));
    press(tester);
    await wait(tester);
    await mouse.moveTo(Offset.zero);
    await wait(tester);
    await mouse.moveTo(tester.getCenter(find.byKey(_key)));
    await menuAlone(tester);

    // The menu closed, the tip comes again.
    await mouse.moveTo(Offset.zero);
    await wait(tester);
    await mouse.moveTo(tester.getCenter(find.byKey(_key)));
    await wait(tester);
    expect(find.text('tip'), findsOne);
    semantics.dispose();
  });

  // What an app opens as a page over the button's: a menu, a dialog, a sheet.
  // It takes no mouse here, so that nothing but its coming hides the tip.
  // The button's page is the app's own, one in a navigator of a shell's, or one
  // in a navigator that itself stands on a plain page, as a router's shell does.
  Widget paged(String where) {
    final page = Builder(
      builder: (context) => Center(
        child: tipped(
          key(() => Navigator.of(context, rootNavigator: true).push(_Over())),
        ),
      ),
    );
    Widget navigator(WidgetBuilder page) => Navigator(
      onGenerateRoute: (_) =>
          PageRouteBuilder<void>(pageBuilder: (context, _, _) => page(context)),
    );
    return harness(switch (where) {
      'a plain page' => navigator((_) => navigator((_) => page)),
      'a shell' => RawAdaptiveShell.branches(
        mode: RawNavigationMode.bar,
        destinations: const [
          RawNavigationDestination(
            label: 'Tasks',
            icon: Icon(IconData(0xe318)),
          ),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        destinationBuilder: (context, destination, details) =>
            Text(destination.label),
        navigationBuilder: (context, details) => const SizedBox(),
        branches: [(_) => page],
      ),
      _ => page,
    });
  }

  for (final where in ['the app', 'a shell', 'a plain page']) {
    testWidgets('a tip goes as its button opens a page over it, in a navigator '
        'of $where', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(paged(where));
      await tester.pumpAndSettle();
      final mouse = await hover(tester, const Duration(milliseconds: 500));
      expect(find.text('tip'), findsOne);
      press(tester);
      await wait(tester);
      expect(find.text('Delete'), findsOne);
      expect(find.text('tip'), findsNothing);

      // Back on the page, it comes again.
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await wait(tester);
      await mouse.moveTo(Offset.zero);
      await wait(tester);
      await mouse.moveTo(tester.getCenter(find.byKey(_key)));
      await wait(tester);
      expect(find.text('tip'), findsOne);
      semantics.dispose();
    });
  }

  testWidgets("a tip for the keys' focus goes as Enter opens a page", (
    tester,
  ) async {
    for (final where in ['the app', 'a plain page']) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(paged(where));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('tip'), findsOne, reason: where);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await wait(tester);
      expect(find.text('Delete'), findsOne);
      expect(find.text('tip'), findsNothing, reason: where);
    }
  });

  testWidgets('with nothing over its page a tip stays, however deep', (
    tester,
  ) async {
    await tester.pumpWidget(paged('a plain page'));
    await tester.pumpAndSettle();
    await hover(tester, const Duration(milliseconds: 500));
    await wait(tester);
    expect(find.text('tip'), findsOne);
  });

  testWidgets("a tip for the keys' focus goes as Enter opens the menu", (
    tester,
  ) async {
    await tester.pumpWidget(menu());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('tip'), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await menuAlone(tester);
  });

  // What opens puts the focus on its first control by itself: nobody went
  // there to read its tip, and the tip would take the first Escape.
  Widget controls(VoidCallback close) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      tipped(key(close)),
      RawButton(
        onPressed: () {},
        builder: (context, states, _) => const Text('Next'),
      ),
    ],
  );

  Widget opener(VoidCallback onPressed) => Center(
    child: RawButton(
      onPressed: onPressed,
      builder: (context, states, _) => const Text('Open'),
    ),
  );

  for (final (what, page) in [
    (
      'a sheet',
      Builder(
        builder: (context) => opener(
          () => Navigator.of(context).push(
            RawBottomSheetRoute<void>(
              builder: (context, details) => controls(details.close),
            ),
          ),
        ),
      ),
    ),
    (
      'a popover',
      RawPopover(
        anchorBuilder: (context, anchor) => opener(anchor.toggle),
        overlayBuilder: (context, info) => controls(() {}),
      ),
    ),
  ]) {
    testWidgets('$what that Enter opens shows no tip on its first control, '
        'and Escape closes it', (tester) async {
      await tester.pumpWidget(harness(page));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await wait(tester);
      bool isOnKey() => Focus.of(
        tester.element(
          find
              .descendant(of: find.byKey(_key), matching: find.byType(SizedBox))
              .first,
        ),
      ).hasPrimaryFocus;
      expect(isOnKey(), isTrue);
      expect(find.text('tip'), findsNothing);

      // Tab away and back, and it shows.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await wait(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await wait(tester);
      expect(isOnKey(), isTrue);
      expect(find.text('tip'), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await wait(tester);
      expect(find.text('tip'), findsNothing);
      expect(find.byKey(_key), findsOne);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await wait(tester);
      expect(find.byKey(_key), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await wait(tester);
      expect(find.byKey(_key), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await wait(tester);
      expect(find.byKey(_key), findsNothing);
    });
  }
}

class _Over extends PopupRoute<void> {
  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildModalBarrier() => const SizedBox.shrink();

  @override
  Widget buildPage(BuildContext context, _, _) =>
      const IgnorePointer(child: Center(child: Text('Delete')));
}
