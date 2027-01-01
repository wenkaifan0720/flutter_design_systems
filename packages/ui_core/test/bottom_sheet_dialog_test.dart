// A sheet with dialogFrom: in a wide window it is a dialog in the middle, in a
// narrow one a sheet at the foot, and it goes from one to the other as the
// window does.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _panel = ValueKey('panel');
const _wide = Size(1000, 800), _narrow = Size(400, 800);

Future<RawBottomSheetRoute<void>> _open(
  WidgetTester tester, {
  Size window = _wide,
  double? dialogFrom = 600,
  List<double>? snapSizes,
  double height = 200,
  bool enableDrag = true,
  RawBottomSheetController? sheetController,
  ValueChanged<RawBottomSheetDetails>? onDetails,
  RouteTransitionsBuilder? transitionBuilder,
  Widget? inside,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeyedSubtree(key: UniqueKey(), child: harness(const SizedBox.expand())),
  );
  final route = RawBottomSheetRoute<void>(
    dialogFrom: dialogFrom,
    snapSizes: snapSizes,
    enableDrag: enableDrag,
    sheetController: sheetController,
    transitionBuilder: transitionBuilder,
    builder: (context, details) {
      onDetails?.call(details);
      return Container(
        key: _panel,
        height: snapSizes == null ? height : null,
        color: const Color(0xFFEEEEEE),
        child: Column(
          children: [
            RawBottomSheetDragHandle(
              builder: (context, _) =>
                  const SizedBox(key: ValueKey('handle'), width: 32, height: 4),
            ),
            ?inside,
          ],
        ),
      );
    },
  );
  tester.state<NavigatorState>(find.byType(Navigator)).push(route).ignore();
  await tester.pumpAndSettle();
  return route;
}

void main() {
  testWidgets('it stands in the middle from its width on, and at the foot '
      'without one', (tester) async {
    for (final (window, from, middle) in [
      (const Size(599, 800), 600.0, false),
      (const Size(600, 800), 600.0, true),
      (_wide, 600.0, true),
      (_wide, null, false),
      (_wide, 1024.0, false),
    ]) {
      late RawBottomSheetDetails details;
      await _open(
        tester,
        window: window,
        dialogFrom: from,
        onDetails: (d) => details = d,
      );
      final panel = tester.getRect(find.byKey(_panel));
      expect(details.isDialog, middle, reason: '$window from $from');
      expect(
        RawBottomSheetRoute.isDialogOf(tester.element(find.byKey(_panel))),
        middle,
      );
      expect(panel.bottom, middle ? 500 : 800, reason: '$window from $from');
      expect(
        find.byKey(const ValueKey('handle')),
        middle ? findsNothing : findsOneWidget,
      );
    }
    expect(
      RawBottomSheetRoute.isDialogOf(tester.element(find.byType(Navigator))),
      isFalse,
    );
  });

  testWidgets('it keeps clear of the window, its insets and the keyboard', (
    tester,
  ) async {
    tester.view
      ..padding = const FakeViewPadding(left: 47, right: 47, bottom: 21)
      ..viewPadding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
    await _open(tester, window: const Size(844, 390), height: 2000);
    expect(
      tester.getRect(find.byKey(_panel)),
      const Rect.fromLTRB(63, 16, 781, 353),
    );
    final inside = MediaQuery.of(tester.element(find.byKey(_panel)));
    expect(inside.padding, EdgeInsets.zero);
    expect(inside.viewInsets, EdgeInsets.zero);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(_panel)),
      const Rect.fromLTRB(63, 16, 781, 174),
    );
  });

  testWidgets('with sizes it takes the largest, and nothing makes it another', (
    tester,
  ) async {
    late RawBottomSheetDetails details;
    final controller = RawBottomSheetController();
    addTearDown(controller.dispose);
    await _open(
      tester,
      snapSizes: const [.25, .5],
      sheetController: controller,
      onDetails: (d) => details = d,
    );
    const half = Rect.fromLTRB(16, 208, 984, 592);
    expect(tester.getRect(find.byKey(_panel)), half);
    expect(details.size.value, .5);
    controller.jumpTo(.25);
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(_panel), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_panel)), half);
    // At the foot it has the size that was asked for.
    tester.view.physicalSize = _narrow;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_panel)).height, 200);
  });

  testWidgets('a screen reader hears a dialog in the middle, a bottom sheet at '
      'the foot, each with one node', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (window, name, role) in [
      (_wide, 'Dialog', SemanticsRole.dialog),
      (_narrow, 'Bottom Sheet', SemanticsRole.none),
    ]) {
      await _open(tester, window: window);
      final node = tester.getSemantics(find.bySemanticsLabel(name));
      expect(node.role, role);
      expect(node.flagsCollection.namesRoute, isTrue);
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.dismiss),
        isTrue,
      );
    }
    semantics.dispose();
  });

  testWidgets('beside it a press reaches the barrier, a drag moves nothing', (
    tester,
  ) async {
    final route = await _open(tester);
    await tester.drag(find.byKey(_panel), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(route.isActive, isTrue);
    await tester.tapAt(const Offset(500, 40));
    await tester.pumpAndSettle();
    expect(route.isActive, isFalse);
  });

  testWidgets(
    'it fades in a little under its place, and keeps what is in it as '
    'the window changes',
    (tester) async {
      final key = GlobalKey<EditableTextState>();
      final controller = TextEditingController(), focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      await _open(
        tester,
        inside: EditableText(
          key: key,
          controller: controller,
          focusNode: focus,
          style: const TextStyle(fontSize: 14),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF000000),
        ),
      );
      final rest = tester.getRect(find.byKey(_panel));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(
        tester.getRect(find.byKey(_panel)).top - rest.top,
        inExclusiveRange(0, 24),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_panel), findsNothing);
    },
  );

  testWidgets('with a transitionBuilder it comes and goes as that draws it, in '
      'the middle alone', (tester) async {
    for (final (window, middle) in [(_wide, true), (_narrow, false)]) {
      Animation<double>? open;
      final states = <State>{};
      await _open(
        tester,
        window: window,
        transitionBuilder: (context, animation, _, child) {
          open = animation;
          return KeyedSubtree(key: const ValueKey('own'), child: child);
        },
        inside: StatefulBuilder(
          builder: (context, _) {
            states.add((context as StatefulElement).state);
            return const SizedBox();
          },
        ),
      );
      final rest = tester.getRect(find.byKey(_panel));
      expect(tester.getRect(find.byKey(const ValueKey('own'))), rest);
      expect(open!.value, 1);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final now = tester.getRect(find.byKey(_panel));
      if (middle) {
        expect(now, rest);
        expect(open!.value, inExclusiveRange(0, 1));
        expect(
          find.ancestor(
            of: find.byKey(_panel),
            matching: find.byWidgetPredicate(
              (widget) => widget is FadeTransition && widget.opacity.value < 1,
            ),
          ),
          findsNothing,
        );
      } else {
        expect(now.top, greaterThan(rest.top));
        expect(open!.value, 1);
      }
      await tester.pumpAndSettle();
      // The same panel as the window grows narrow or wide.
      states.clear();
      await _open(
        tester,
        window: window,
        transitionBuilder: (context, animation, _, child) => child,
        inside: StatefulBuilder(
          builder: (context, _) {
            MediaQuery.widthOf(context);
            states.add((context as StatefulElement).state);
            return const SizedBox();
          },
        ),
      );
      tester.view.physicalSize = middle ? _narrow : _wide;
      await tester.pumpAndSettle();
      expect(states, hasLength(1));
    }
  });

  testWidgets('a finger on it as the window grows wide lets it go open', (
    tester,
  ) async {
    final route = await _open(tester, window: _narrow);
    final finger = await tester.startGesture(const Offset(200, 700));
    for (var i = 0; i < 8; i++) {
      await finger.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.getRect(find.byKey(_panel)).top, greaterThan(650));
    tester.view.physicalSize = _wide;
    await tester.pump();
    await finger.moveBy(const Offset(0, 20));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_panel)).top, 300);
    expect(route.navigator!.userGestureInProgress, isFalse);
    await finger.up();
    await tester.pumpAndSettle();
    expect(route.isActive, isTrue);
    // And back at the foot a drag moves it again.
    tester.view.physicalSize = _narrow;
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(_panel), const Offset(0, 190));
    await tester.pumpAndSettle();
    expect(route.isActive, isFalse);
  });

  testWidgets('its page takes the same', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = _wide;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      harness(
        Navigator(
          pages: [
            const RawPage<void>(
              transitionsBuilder: FadeUpwardsPageTransitionsBuilder(),
              child: SizedBox.expand(),
            ),
            RawBottomSheetPage<void>(
              dialogFrom: 600,
              builder: (context, details) =>
                  const SizedBox(key: _panel, height: 200),
            ),
          ],
          onDidRemovePage: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_panel)).top, 300);
  });
}
