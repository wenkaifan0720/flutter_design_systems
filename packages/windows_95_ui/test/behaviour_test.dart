import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  testWidgets('a pressed button moves its word by one pixel', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      app(Win95Button(onPressed: () => pressed++, child: const Text('OK'))),
    );
    final rest = tester.getTopLeft(find.text('OK'));
    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(Win95Button)),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getTopLeft(find.text('OK')) - rest, const Offset(1, 1));
    await mouse.up();
    await tester.pump();
    expect(tester.getTopLeft(find.text('OK')), rest);
    expect(pressed, 1);
  }, variant: desktop);

  testWidgets('Space and Enter press the focused button', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      app(
        Win95Button(
          autofocus: true,
          onPressed: () => pressed++,
          child: const Text('OK'),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(pressed, 2);
  }, variant: desktop);

  testWidgets('a word of a checkbox ticks it, and so does Space', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<bool>(
          false,
          (value, change) => Win95Checkbox(
            value: value,
            onChanged: (next) => change(next ?? false),
            label: const Text('Show names'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show names'));
    await tester.pumpAndSettle();
    expect(valueOf<bool>(tester), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(valueOf<bool>(tester), isFalse);
  }, variant: desktop);

  testWidgets('the arrows choose among radio buttons', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<String>(
          'Daily',
          (value, change) => Win95RadioGroup<String>(
            options: const ['Daily', 'Weekly', 'Monthly'],
            groupValue: value,
            labelOf: (option) => option,
            onChanged: change,
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'Weekly');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'Monthly');
  }, variant: desktop);

  Widget select(String value, ValueChanged<String> change) =>
      Win95Select<String>(
        items: const [
          Win95SelectItem(value: 'a', label: 'Desktop'),
          Win95SelectItem(value: 'b', label: 'My documents'),
        ],
        value: value,
        onChanged: change,
      );

  testWidgets('a select opens its list right below it and as wide', (
    tester,
  ) async {
    await tester.pumpWidget(app(Kept<String>('a', select)));
    final field = tester.getRect(find.byType(Win95Select<String>));
    await tester.tap(
      find.byType(Win95Select<String>),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final first = tester.getRect(find.text('My documents'));
    expect(first.top, field.bottom + 1 + 13);
    expect(first.left, field.left + 1 + 2);
    await tester.tap(find.text('My documents'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'b');
    expect(find.text('Desktop'), findsNothing);
  }, variant: desktop);

  testWidgets('a checkbox goes from partly checked to checked first', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<bool?>(
          null,
          (value, change) =>
              Win95Checkbox(value: value, tristate: true, onChanged: change),
        ),
      ),
    );
    final seen = <bool?>[];
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(Win95Checkbox));
      await tester.pump();
      seen.add(valueOf<bool?>(tester));
    }
    expect(seen, [true, false, null]);
  }, variant: desktop);

  testWidgets('a select opens on the press, and a held mouse chooses', (
    tester,
  ) async {
    await tester.pumpWidget(app(Kept<String>('a', select)));
    final field = tester.getCenter(find.byType(Win95Select<String>));
    final mouse = await tester.startGesture(
      field,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('My documents'), findsOneWidget);
    // Let go where it was pressed, it stays open.
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('My documents'), findsOneWidget);
    await mouse.down(field);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('My documents'), findsNothing);
    await mouse.down(field);
    await tester.pumpAndSettle();
    await mouse.moveTo(tester.getCenter(find.text('My documents')));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'b');
    expect(find.text('Desktop'), findsNothing);
  }, variant: desktop);

  testWidgets('Escape closes the list and the keyboard stays on the field', (
    tester,
  ) async {
    await tester.pumpWidget(app(Kept<String>('a', select)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('My documents'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('My documents'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('My documents'), findsOneWidget);
  }, variant: desktop);

  testWidgets('typing in a combobox opens what fits', (tester) async {
    String? chosen;
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 160,
          child: Win95Combobox<String>(
            options: const ['notepad', 'scandskw'],
            onSelected: (option) => chosen = option,
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'note');
    await tester.pumpAndSettle();
    expect(find.text('scandskw'), findsNothing);
    await tester.tap(find.text('notepad'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(chosen, 'notepad');
  }, variant: desktop);

  testWidgets('the small buttons and the arrows change a number', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<double?>(
          3,
          (value, change) =>
              Win95NumberField(value: value, min: 0, onChanged: change),
        ),
      ),
    );
    final field = tester.getRect(find.byType(Win95NumberField));
    expect(field.height, 21);
    await tester.tapAt(
      field.topRight + const Offset(-9, 6),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 4);
    await tester.tapAt(
      field.bottomRight + const Offset(-9, -6),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 2);
  }, variant: desktop);

  testWidgets('the box of a checkbox grows with the text', (tester) async {
    Future<Size> box(double scale) async {
      await tester.pumpWidget(
        app(
          Win95Checkbox(value: true, onChanged: (_) {}, semanticLabel: 'Names'),
          textScale: scale,
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(Win95Checkbox));
    }

    expect(await box(1), const Size(13, 13));
    expect(await box(2), const Size(26, 26));
  }, variant: desktop);

  testWidgets('a click gives a control the focus, a finger does not', (
    tester,
  ) async {
    bool hasFocus() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<Win95Checkbox>() !=
        null;
    Widget box() => Win95Checkbox(
      value: false,
      onChanged: (_) {},
      label: const Text('Show names'),
    );
    await tester.pumpWidget(app(box()));
    await tester.tap(find.text('Show names'));
    await tester.pumpAndSettle();
    expect(hasFocus(), isFalse);
    await tester.tap(find.text('Show names'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(hasFocus(), isTrue);
  }, variant: desktop);

  testWidgets('the list of a combobox reaches the edge of the window', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 160,
          child: Win95Combobox<String>(options: ['notepad', 'scandskw']),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'n');
    await tester.pumpAndSettle();
    // One pixel of edge and two before the word.
    expect(tester.getTopLeft(find.text('notepad')).dx, 3);
  }, variant: desktop);

  test('the letter after an & is the access key', () {
    expect(const Win95AccessText('&Apply').accessKey, 'A');
    expect(const Win95AccessText('Save &as').label, 'Save as');
    expect(const Win95AccessText('Save &as').accessKey, 'A');
    expect(const Win95AccessText('R&&D').label, 'R&D');
    expect(const Win95AccessText('R&&D').accessKey, isNull);
  });

  final parts = <String, Widget>{
    'a button': Win95Button(onPressed: () {}, child: const Text('OK')),
    'a checkbox': Win95Checkbox(
      value: true,
      onChanged: (_) {},
      label: const Text('Show names'),
    ),
    'a radio button': Win95Radio<int>(
      value: 1,
      groupValue: 1,
      onChanged: (_) {},
      label: const Text('Daily'),
    ),
    'a select': Win95Select<int>(
      items: const [Win95SelectItem(value: 1, label: 'Desktop')],
      value: 1,
      onChanged: (_) {},
    ),
    'a text field': const Win95TextField(),
    'a combobox': const Win95Combobox<String>(options: ['notepad']),
    'a number field': Win95NumberField(value: 1, onChanged: (_) {}),
    'a time field': Win95TimeField(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name has room for a finger', (tester) async {
      await tester.pumpWidget(
        app(SizedBox(key: const Key('part'), width: 160, child: part)),
      );
      final size = tester.getSize(find.byKey(const Key('part')));
      expect(size.height, greaterThanOrEqualTo(40));
    }, variant: phone);

    testWidgets('$name grows with the text', (tester) async {
      Future<double> height(double scale) async {
        await tester.pumpWidget(
          app(
            SizedBox(key: const Key('part'), width: 160, child: part),
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byKey(const Key('part'))).height;
      }

      final once = await height(1);
      expect(await height(2), greaterThanOrEqualTo(once + 13));
    }, variant: desktop);
  }

  testWidgets('letters of another typeface keep their soft edges', (
    tester,
  ) async {
    Future<bool> isSharp(String hint) async {
      await tester.pumpWidget(
        app(SizedBox(width: 90, child: Win95TextField(hintText: hint))),
      );
      return tester.layers.any((layer) => layer is ColorFilterLayer);
    }

    expect(await isSharp('Words'), isTrue);
    expect(await isSharp('أضف'), isFalse);
  }, variant: desktop);
}
