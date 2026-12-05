// What ui_core hears focus by, over a binding that outlives it: App
// Preview draws each page with ui_core instantiated afresh (its statics
// new) over one Flutter framework, whose pointer router, keyboard and
// semantics binding live on. RawFocusVisible.debugForget stands for that
// fresh instance. Each page watches without an assertion, and leaves
// nothing registered once it goes.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/focus_visible.dart';
import 'package:ui_core/ui_core.dart';

Widget _page(int page) => Directionality(
  key: ValueKey(page),
  textDirection: TextDirection.ltr,
  child: Center(
    child: RawButton(
      semanticLabel: 'Book $page',
      onPressed: () {},
      builder: (context, states, _) => const SizedBox(width: 120, height: 44),
    ),
  ),
);

Future<void> _press(WidgetTester tester) async {
  final gesture = await tester.startGesture(
    const Offset(5, 5),
    kind: PointerDeviceKind.mouse,
  );
  await gesture.up();
  await tester.pump();
}

int get _routes => GestureBinding.instance.pointerRouter.debugGlobalRouteCount;

void main() {
  testWidgets('page after page, each with fresh statics: each draws, the '
      'input decides on each, and the last leaves no route', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final before = _routes;
    for (var page = 0; page < 4; page++) {
      RawFocusVisible.debugForget();
      await tester.pumpWidget(_page(page));
      expect(tester.takeException(), isNull, reason: 'page $page');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(RawFocusVisible.shown, isTrue, reason: 'page $page');
      await _press(tester);
      expect(RawFocusVisible.shown, isFalse, reason: 'page $page');
    }
    await tester.pumpWidget(const SizedBox());
    expect(_routes, before);
  });

  testWidgets('fresh statics while the last page still stands: the new page '
      'draws beside it, and both leave no route', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final before = _routes;
    await tester.pumpWidget(Column(children: [_page(0)]));
    RawFocusVisible.debugForget();
    await tester.pumpWidget(Column(children: [_page(0), _page(1)]));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(Column(children: [_page(1)]));
    await tester.pumpWidget(const SizedBox());
    expect(_routes, before);
  });

  testWidgets('the highlight mode is heard while a part stands, and not once '
      'the last has gone', (tester) async {
    var told = 0;
    void tell() => told++;
    RawFocusVisible.addListener(tell);
    addTearDown(() => RawFocusVisible.removeListener(tell));
    Future<void> switchMode() async {
      // A touch, then a key: the key's handler, then the mode switch.
      await tester.tapAt(const Offset(5, 5));
      await tester.sendKeyEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      expect(
        FocusManager.instance.highlightMode,
        FocusHighlightMode.traditional,
      );
    }

    await tester.pumpWidget(_page(0));
    await switchMode();
    expect(told, greaterThan(0));
    await tester.pumpWidget(const SizedBox());
    told = 0;
    await switchMode();
    expect(told, 0, reason: 'nothing left registered');
  });

  testWidgets(
    'each focus manager keeps its own word: a press under one hides focus '
    'there alone, and it is still hidden when that manager returns',
    (tester) async {
      await tester.pumpWidget(_page(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _press(tester);
      expect(RawFocusVisible.shown, isFalse);
      final owner = tester.binding.buildOwner!;
      final first = owner.focusManager;
      final second = FocusManager();
      addTearDown(second.dispose);
      owner.focusManager = second;
      expect(RawFocusVisible.shown, isTrue, reason: 'a new manager starts');
      owner.focusManager = first;
      expect(RawFocusVisible.shown, isFalse, reason: 'the first kept it');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
