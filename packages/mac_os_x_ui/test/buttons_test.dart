import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';

import 'app.dart';

// What the window shows now.
Future<ByteData> _look(WidgetTester tester, GlobalKey key) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage();
  final bytes = (await tester.runAsync(image.toByteData))!;
  image.dispose();
  return bytes;
}

void main() {
  useWholePixels();

  final seen = GlobalKey();
  late List<String> acted;
  setUp(() => acted = []);

  // A dialog with two buttons and [more] over them.
  Widget dialog({Widget? more, bool isDialog = true}) => app(
    MacOsXDefaults(
      isDialog: isDialog,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (more != null) SizedBox(width: 160, child: more),
          MacOsXButton(
            isCancel: true,
            onPressed: () => acted.add('Cancel'),
            child: const Text('Cancel'),
          ),
          RepaintBoundary(
            key: seen,
            child: MacOsXButton(
              isDefault: true,
              onPressed: () => acted.add('OK'),
              child: const Text('OK'),
            ),
          ),
        ],
      ),
    ),
  );

  // Whether the face of the OK button is blue now.
  Future<bool> isBlue(WidgetTester tester) async {
    final bytes = await _look(tester, seen);
    final size = tester.getSize(find.byKey(seen));
    final at = (size.height.toInt() ~/ 2 * size.width.toInt() + 12) * 4;
    return bytes.getUint8(at + 2) - bytes.getUint8(at) > 40;
  }

  testWidgets('Return presses the default button, after it was dark for a '
      'moment', (tester) async {
    await tester.pumpWidget(dialog());
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 130));
    expect(acted, isEmpty);
    await tester.pump(const Duration(milliseconds: 10));
    expect(acted, ['OK']);
  }, variant: desktop);

  testWidgets('Escape and ⌘. press the one that cancels', (tester) async {
    await tester.pumpWidget(dialog());
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 140));
    expect(acted, ['Cancel']);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pump(const Duration(milliseconds: 140));
    expect(acted, ['Cancel', 'Cancel']);
  }, variant: desktop);

  testWidgets('Return presses the button that has the focus', (tester) async {
    await tester.pumpWidget(dialog());
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 300));
    expect(acted, ['Cancel']);
  }, variant: desktop);

  testWidgets('a field of the dialog takes the focus, and Return still presses '
      'the default button', (tester) async {
    await tester.pumpWidget(dialog(more: const MacOsXTextField()));
    await tester.pump();
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 140));
    expect(acted, ['OK']);
  }, variant: desktop);

  testWidgets('in a field of several lines Return begins a new one', (
    tester,
  ) async {
    await tester.pumpWidget(dialog(more: const MacOsXTextField(maxLines: 3)));
    await tester.pump();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 300));
    expect(acted, isEmpty);
  }, variant: desktop);

  testWidgets('while another button is held only that one is blue', (
    tester,
  ) async {
    await tester.pumpWidget(dialog());
    await tester.pump();
    expect(await isBlue(tester), isTrue);
    final mouse = await tester.startGesture(
      tester.getCenter(find.text('Cancel')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(await isBlue(tester), isFalse);
    await mouse.moveBy(const Offset(200, 0));
    await tester.pump();
    expect(await isBlue(tester), isFalse);
    await mouse.up();
    await tester.pump();
    expect(await isBlue(tester), isTrue);
    expect(acted, isEmpty);
  }, variant: desktop);

  testWidgets('a default button that is off is not blue, and Return does '
      'nothing', (tester) async {
    await tester.pumpWidget(
      app(
        MacOsXDefaults(
          isDialog: true,
          child: RepaintBoundary(
            key: seen,
            child: const MacOsXButton(
              isDefault: true,
              onPressed: null,
              child: Text('OK'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(await isBlue(tester), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  }, variant: desktop);

  testWidgets('the default button breathes once a second in 28 steps, and '
      'stands still with Reduce Motion', (tester) async {
    Widget button({bool reduceMotion = false}) => app(
      MacOsXButton(isDefault: true, onPressed: () {}, child: const Text('OK')),
      reduceMotion: reduceMotion,
    );
    await tester.pumpWidget(button());
    var drawn = 0;
    tester.binding.addPersistentFrameCallback((_) => drawn++);
    Future<int> frames() async {
      drawn = 0;
      for (var i = 0; i < 1000; i += 4) {
        await tester.binding.delayed(const Duration(milliseconds: 4));
        if (tester.binding.hasScheduledFrame) await tester.pump();
      }
      return drawn;
    }

    await frames();
    expect(await frames(), inInclusiveRange(26, 30));
    await tester.pumpWidget(button(reduceMotion: true));
    await tester.pumpAndSettle();
    expect(await frames(), 0);
  }, variant: desktop);

  // Each part with what there is to press in it.
  final parts = <String, (Widget Function(VoidCallback act), Finder)>{
    'a button': (
      (act) => MacOsXButton(onPressed: act, child: const Text('Print')),
      find.byType(MacOsXButton),
    ),
    'a checkbox': (
      (act) => MacOsXCheckbox(
        value: false,
        label: const Text('Wrap'),
        onChanged: (_) => act(),
      ),
      find.byType(MacOsXCheckbox),
    ),
    'a radio button': (
      (act) => MacOsXRadio<int>(
        value: 1,
        groupValue: 2,
        label: const Text('One'),
        onChanged: (_) => act(),
      ),
      find.byType(MacOsXRadio<int>),
    ),
  };
  for (final MapEntry(key: name, value: (build, finder)) in parts.entries) {
    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      testWidgets('$name goes up when the ${kind.name} leaves it, and down '
          'again when it comes back', (tester) async {
        var times = 0;
        Future<Uint8List> look() async {
          await tester.pumpAndSettle();
          return (await _look(tester, seen)).buffer.asUint8List();
        }

        await tester.pumpWidget(
          RepaintBoundary(
            key: seen,
            child: app(
              Padding(
                padding: const EdgeInsets.all(60),
                child: build(() => times++),
              ),
            ),
          ),
        );
        final inside = tester.getCenter(finder);
        final outside =
            tester.getRect(finder).bottomRight + const Offset(30, 30);
        final pointer = await tester.startGesture(inside, kind: kind);
        final down = await look();
        await pointer.moveTo(outside);
        expect(await look(), isNot(down));
        await pointer.moveTo(inside);
        expect(await look(), down);
        await pointer.up();
        await tester.pumpAndSettle();
        expect(times, 1);

        // Let go outside, it does nothing.
        final other = await tester.startGesture(inside, kind: kind);
        await tester.pump();
        await other.moveTo(outside);
        await tester.pump();
        await other.up();
        await tester.pumpAndSettle();
        expect(times, 1);
      }, variant: kind == PointerDeviceKind.mouse ? desktop : phone);
    }
  }
}
