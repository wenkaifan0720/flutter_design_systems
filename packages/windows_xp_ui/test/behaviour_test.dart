import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:windows_xp_ui/windows_xp_ui.dart';

import 'app.dart';

void main() {
  useWholePixels();

  testWidgets('a button is pressed by letting go of the mouse on it', (
    tester,
  ) async {
    var pressed = 0;
    await tester.pumpWidget(
      app(WinXpButton(onPressed: () => pressed++, child: const Text('OK'))),
    );
    final rest = tester.getTopLeft(find.text('OK'));
    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(WinXpButton)),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getTopLeft(find.text('OK')), rest);
    await mouse.moveBy(const Offset(0, 200));
    await mouse.up();
    await tester.pump();
    expect(pressed, 0);
    await mouse.moveBy(const Offset(0, -200));
    await mouse.down(tester.getCenter(find.byType(WinXpButton)));
    await mouse.up();
    await tester.pump();
    expect(pressed, 1);
  }, variant: desktop);

  testWidgets('Space and Enter press the focused button', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      app(
        WinXpButton(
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

  testWidgets('Enter presses the default button, or the one with the focus', (
    tester,
  ) async {
    final pressed = <String>[];
    Widget button(String name, {bool isDefault = false}) => WinXpButton(
      isDefault: isDefault,
      onPressed: () => pressed.add(name),
      child: Text(name),
    );
    await tester.pumpWidget(
      app(
        WinXpDefaults(
          child: Row(
            children: [
              const SizedBox(width: 90, child: WinXpTextField()),
              button('OK', isDefault: true),
              button('Cancel'),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(pressed, ['OK', 'Cancel']);
  }, variant: desktop);

  testWidgets('the arrows change the tab, and skip one that is off', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<int>(
          0,
          (value, change) => SizedBox(
            height: 90,
            child: WinXpTabs(
              tabs: const [
                WinXpTab(label: 'Day'),
                WinXpTab(label: 'Week', enabled: false),
                WinXpTab(label: 'Month'),
              ],
              selectedIndex: value,
              onChanged: change,
              child: Text('Page $value'),
            ),
          ),
          width: 200,
        ),
      ),
    );
    await tester.tap(find.text('Month'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(valueOf<int>(tester), 0);
  }, variant: desktop);

  testWidgets('a slider follows the mouse and the arrows', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<double>(
          .5,
          (value, change) =>
              WinXpSlider(value: value, divisions: 4, onChanged: change),
        ),
      ),
    );
    await tester.dragFrom(
      tester.getCenter(find.byType(WinXpSlider)),
      const Offset(200, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(valueOf<double>(tester), 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(valueOf<double>(tester), .75);
  }, variant: desktop);

  testWidgets('a word of a checkbox ticks it, and so does Space', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<bool>(
          false,
          (value, change) => WinXpCheckbox(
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
          (value, change) => WinXpRadioGroup<String>(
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
      WinXpSelect<String>(
        items: const [
          WinXpSelectItem(value: 'a', label: 'Desktop'),
          WinXpSelectItem(value: 'b', label: 'My documents'),
        ],
        value: value,
        onChanged: change,
      );

  testWidgets('a select opens its list right below it and as wide', (
    tester,
  ) async {
    await tester.pumpWidget(app(Kept<String>('a', select)));
    final field = tester.getRect(find.byType(WinXpSelect<String>));
    await tester.tap(
      find.byType(WinXpSelect<String>),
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
              WinXpCheckbox(value: value, tristate: true, onChanged: change),
        ),
      ),
    );
    final seen = <bool?>[];
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(WinXpCheckbox));
      await tester.pump();
      seen.add(valueOf<bool?>(tester));
    }
    expect(seen, [true, false, null]);
  }, variant: desktop);

  testWidgets('a select opens on the press, and a held mouse chooses', (
    tester,
  ) async {
    await tester.pumpWidget(app(Kept<String>('a', select)));
    final field = tester.getCenter(find.byType(WinXpSelect<String>));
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
          child: WinXpCombobox<String>(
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
              WinXpNumberField(value: value, min: 0, onChanged: change),
        ),
      ),
    );
    final field = tester.getRect(find.byType(WinXpNumberField));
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
          WinXpCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Names'),
          textScale: scale,
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(WinXpCheckbox));
    }

    expect(await box(1), const Size(13, 13));
    expect(await box(2), const Size(26, 26));
  }, variant: desktop);

  testWidgets('a click gives a control the focus, a finger does not', (
    tester,
  ) async {
    bool hasFocus() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<WinXpCheckbox>() !=
        null;
    Widget box() => WinXpCheckbox(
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
          child: WinXpCombobox<String>(options: ['notepad', 'scandskw']),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'n');
    await tester.pumpAndSettle();
    // One pixel of edge and two before the word.
    expect(tester.getTopLeft(find.text('notepad')).dx, 3);
  }, variant: desktop);

  test('the letter after an & is the access key', () {
    expect(const WinXpAccessText('&Apply').accessKey, 'A');
    expect(const WinXpAccessText('Save &as').label, 'Save as');
    expect(const WinXpAccessText('Save &as').accessKey, 'A');
    expect(const WinXpAccessText('R&&D').label, 'R&D');
    expect(const WinXpAccessText('R&&D').accessKey, isNull);
  });

  testWidgets('the access key has its line once Alt is pressed', (
    tester,
  ) async {
    var pressed = 0;
    await tester.pumpWidget(
      app(
        WinXpDefaults(
          child: WinXpButton(
            autofocus: true,
            onPressed: () => pressed++,
            child: const WinXpAccessText('&Apply'),
          ),
        ),
      ),
    );
    await tester.pump();
    final words = find.byType(WinXpAccessText);
    expect(words, isNot(paints..rect()));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();
    expect(words, paints..rect());
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();
    expect(pressed, 1);
    expect(words, paints..rect());
  }, variant: desktop);

  final parts = <String, Widget>{
    'a button': WinXpButton(onPressed: () {}, child: const Text('OK')),
    'a checkbox': WinXpCheckbox(
      value: true,
      onChanged: (_) {},
      label: const Text('Show names'),
    ),
    'a radio button': WinXpRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: (_) {},
      label: const Text('Daily'),
    ),
    'a select': WinXpSelect<int>(
      items: const [WinXpSelectItem(value: 1, label: 'Desktop')],
      value: 1,
      onChanged: (_) {},
    ),
    'a text field': const WinXpTextField(),
    'a combobox': const WinXpCombobox<String>(options: ['notepad']),
    'a number field': WinXpNumberField(value: 1, onChanged: (_) {}),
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
        app(SizedBox(width: 90, child: WinXpTextField(hintText: hint))),
      );
      return tester.layers.any((layer) => layer is ColorFilterLayer);
    }

    expect(await isSharp('Words'), isTrue);
    expect(await isSharp('أضف'), isFalse);
  }, variant: desktop);

  testWidgets(
    'a progress bar without a value moves, unless motion is reduced',
    (tester) async {
      Widget bar({double? value, bool reduceMotion = false}) => app(
        SizedBox(
          width: 100,
          child: WinXpProgressBar(value: value, semanticLabel: 'Copying'),
        ),
        reduceMotion: reduceMotion,
      );
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(bar());
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(bar(reduceMotion: true));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pumpWidget(bar(value: .4));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      final heard = tester.getSemantics(find.byType(WinXpProgressBar));
      expect((heard.label, heard.value.startsWith('40')), ('Copying', true));
      semantics.dispose();
    },
    variant: desktop,
  );

  testWidgets('a field with several lines has a bar with a mouse, and keeps '
      'its width', (tester) async {
    final text = TextEditingController(text: 'One\nTwo\nThree\nFour\nFive');
    addTearDown(text.dispose);
    Widget field() => app(
      SizedBox(
        width: 160,
        child: WinXpTextField(controller: text, maxLines: 3),
      ),
    );
    await tester.pumpWidget(field());
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(WinXpTextField));
    final words = tester.getRect(find.byType(EditableText));
    expect(box.right - words.right, greaterThanOrEqualTo(17 + 2));
    // A press on the arrow at the foot goes on by a line.
    final state = tester.state<EditableTextState>(find.byType(EditableText));
    final before = state.widget.scrollController!.offset;
    await tester.tapAt(
      box.bottomRight - const Offset(9, 9),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(state.widget.scrollController!.offset, greaterThan(before));
    text.text = 'One';
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(EditableText)).right,
      greaterThan(words.right),
    );
  }, variant: desktop);
}
