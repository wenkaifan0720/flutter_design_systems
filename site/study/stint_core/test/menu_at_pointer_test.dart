// The menu of what is under the pointer: a right click, Control and a click on a Mac,
// a finger that stays, and the keys for it.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';

void main() {
  late List<Offset> opened;
  late int pressed;
  final row = FocusNode();

  setUp(() {
    opened = [];
    pressed = 0;
  });
  tearDownAll(row.dispose);

  // A row 200 wide and 40 high whose corner is at 100, 60.
  Future<void> show(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
    bool hasMenu = true,
    bool held = false,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: Stack(
        children: [
          Positioned(
            left: 100,
            top: 60,
            width: 200,
            height: 40,
            child: MenuAtPointer(
              open: hasMenu
                  ? (anchor, at) {
                      final box = anchor.findRenderObject()! as RenderBox;
                      expect(box.size, Size.zero);
                      expect(box.localToGlobal(Offset.zero), at);
                      opened.add(at);
                    }
                  : null,
              held: held,
              child: GestureDetector(
                onTap: () => pressed++,
                child: Focus(
                  focusNode: row,
                  child: const ColoredBox(color: Color(0xFFEEEEEE)),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> click(
    WidgetTester tester,
    Offset at, {
    int buttons = kPrimaryButton,
  }) async {
    await tester.tapAt(at, buttons: buttons, kind: PointerDeviceKind.mouse);
    await tester.pump();
  }

  testWidgets('a right click opens it where it is', (tester) async {
    await show(tester);
    await click(tester, const Offset(130, 70), buttons: kSecondaryButton);
    await click(tester, const Offset(290, 95), buttons: kSecondaryButton);
    expect(opened, const [Offset(130, 70), Offset(290, 95)]);
    expect(pressed, 0);
    await show(tester, hasMenu: false);
    await click(tester, const Offset(130, 70), buttons: kSecondaryButton);
    expect(opened, hasLength(2));
  });

  testWidgets(
    'on a Mac Control makes a click a right click',
    (tester) async {
      await show(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await click(tester, const Offset(130, 70));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      final mac = defaultTargetPlatform == TargetPlatform.macOS;
      expect((opened.length, pressed), mac ? (1, 0) : (0, 1));
      await click(tester, const Offset(130, 70));
      expect((opened.length, pressed), mac ? (1, 1) : (0, 2));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  testWidgets('a finger that stays opens it, a mouse or a tap does not', (
    tester,
  ) async {
    Future<void> hold(PointerDeviceKind kind) async {
      final finger = await tester.startGesture(
        const Offset(130, 70),
        kind: kind,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await finger.up();
      await tester.pump();
    }

    await show(tester, held: true);
    await hold(PointerDeviceKind.touch);
    expect(opened, const [Offset(130, 70)]);
    expect(pressed, 0);
    await hold(PointerDeviceKind.mouse);
    await tester.tapAt(const Offset(130, 70));
    await tester.pump();
    expect((opened.length, pressed), (1, 2));
    await show(tester);
    await hold(PointerDeviceKind.touch);
    expect((opened.length, pressed), (1, 3), reason: 'not asked for');
  });

  testWidgets('the keys for it open it under what has the focus', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await show(tester, direction: direction);
      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      expect(opened, isEmpty, reason: 'nothing has the focus');
      row.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.pump();
      expect(opened, isEmpty, reason: 'F10 alone');
      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      final corner = Offset(direction == TextDirection.ltr ? 100 : 300, 100);
      expect(opened, [corner, corner]);
      opened.clear();
      row.unfocus();
      await tester.pump();
    }
  });
}
