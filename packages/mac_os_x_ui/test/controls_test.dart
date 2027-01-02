import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';

import 'app.dart';

void main() {
  useWholePixels();

  // Lets time pass as on a screen of 100 frames a second.
  Future<void> after(WidgetTester tester, int milliseconds) async {
    for (var passed = 0; passed < milliseconds; passed += 10) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  Widget select(String value, ValueChanged<String> change) => Padding(
    padding: const EdgeInsets.only(top: 100, left: 40),
    child: MacOsXSelect<String>(
      items: const [
        MacOsXSelectItem(value: 'a', label: 'Name'),
        MacOsXSelectItem(value: 'b', label: 'Date Modified'),
        MacOsXSelectItem(value: 'c', label: 'Size'),
      ],
      value: value,
      onChanged: change,
    ),
  );
  final popUp = find.byType(MacOsXSelect<String>);

  testWidgets('the menu of a pop-up button lies over it, with the same words '
      'over each other', (tester) async {
    await tester.pumpWidget(app(Kept<String>('b', select)));
    final closed = tester.getTopLeft(find.text('Date Modified'));
    await tester.tap(popUp, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 400));
    final row = tester.getTopLeft(find.text('Date Modified').last);
    expect((row.dx - closed.dx).abs(), lessThanOrEqualTo(1));
    expect((row.dy - closed.dy).abs(), lessThanOrEqualTo(2));
    expect(tester.getTopLeft(find.text('Name')).dy, lessThan(row.dy));
  }, variant: desktop);

  testWidgets('a pop-up button opens on the press, and a held mouse chooses '
      'where it is let go', (tester) async {
    await tester.pumpWidget(app(Kept<String>('a', select)));
    final mouse = await tester.startGesture(
      tester.getCenter(popUp),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(find.text('Size'), findsOneWidget);
    await after(tester, 400);
    await mouse.moveTo(tester.getCenter(find.text('Size')));
    await tester.pump();
    await mouse.up();
    // It blinks first.
    await after(tester, 100);
    expect(valueOf<String>(tester), 'a');
    expect(find.text('Name'), findsWidgets);
    await after(tester, 400);
    expect(valueOf<String>(tester), 'c');
    expect(find.text('Name'), findsNothing);
  }, variant: desktop);

  testWidgets('a short press leaves the menu open, and a press beside it '
      'closes it', (tester) async {
    await tester.pumpWidget(page(Kept<String>('a', select)));
    await tester.tap(popUp, kind: PointerDeviceKind.mouse);
    await after(tester, 1000);
    expect(find.text('Size'), findsOneWidget);
    await tester.tapAt(const Offset(700, 500), kind: PointerDeviceKind.mouse);
    await after(tester, 400);
    expect(find.text('Size'), findsNothing);
    expect(valueOf<String>(tester), 'a');
  }, variant: desktop);

  testWidgets('with Reduce Motion the menu does not blink', (tester) async {
    await tester.pumpWidget(app(Kept<String>('a', select), reduceMotion: true));
    await tester.tap(popUp, kind: PointerDeviceKind.mouse);
    await after(tester, 400);
    await tester.tap(find.text('Size'), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(valueOf<String>(tester), 'c');
  }, variant: desktop);

  testWidgets('the words of a checkbox check it, and so does Space', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<bool>(
          false,
          (value, change) => MacOsXCheckbox(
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

  testWidgets('a checkbox goes from partly checked to checked first', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<bool?>(
          null,
          (value, change) =>
              MacOsXCheckbox(value: value, tristate: true, onChanged: change),
        ),
      ),
    );
    final seen = <bool?>[];
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(MacOsXCheckbox));
      await tester.pump();
      seen.add(valueOf<bool?>(tester));
    }
    expect(seen, [true, false, null]);
  }, variant: desktop);

  testWidgets('the arrows choose among radio buttons', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<String>(
          'Daily',
          (value, change) => MacOsXRadioGroup<String>(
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

  Widget number(double? value, ValueChanged<double?> change) =>
      MacOsXNumberField(value: value, onChanged: change);

  testWidgets('a held arrow goes on after 400 milliseconds, ten times a '
      'second, and waits outside', (tester) async {
    await tester.pumpWidget(app(Kept<double?>(45, number)));
    final field = tester.getRect(find.byType(MacOsXNumberField));
    final up = Offset(field.right - 6, field.top + 6);
    double? now() => valueOf<double?>(tester);
    final mouse = await tester.startGesture(up, kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(now(), 46);
    await after(tester, 390);
    expect(now(), 46);
    await after(tester, 10);
    expect(now(), 47);
    await after(tester, 500);
    expect(now(), 52);
    await mouse.moveTo(Offset(field.right + 40, up.dy));
    await after(tester, 1000);
    expect(now(), 52);
    await mouse.moveTo(up);
    await after(tester, 500);
    expect(now(), greaterThan(53));
    await mouse.up();
    final last = now();
    await after(tester, 1000);
    expect(now(), last);
  }, variant: desktop);

  testWidgets('the arrows and the arrow keys change a number', (tester) async {
    await tester.pumpWidget(app(Kept<double?>(45, number)));
    final field = tester.getRect(find.byType(MacOsXNumberField));
    await tester.tapAt(
      Offset(field.right - 6, field.bottom - 6),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 44);
    final typed = tester.widget<EditableText>(find.byType(EditableText));
    expect(typed.focusNode.hasFocus, isFalse);
    await tester.tap(find.byType(EditableText), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(typed.focusNode.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 45);
    // To the next whole ten.
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pumpAndSettle();
    expect(valueOf<double?>(tester), 50);
  }, variant: desktop);

  Widget tabs(int value, ValueChanged<int> change, {double height = 120}) =>
      SizedBox(
        height: height,
        child: MacOsXTabs(
          tabs: const [
            MacOsXTab(label: 'General'),
            MacOsXTab(label: 'Sound'),
            MacOsXTab(label: 'Network', enabled: false),
            MacOsXTab(label: 'Display'),
          ],
          selectedIndex: value,
          onChanged: change,
          child: Text('Page $value'),
        ),
      );

  testWidgets('a tab opens its page, and the arrows go on from it', (
    tester,
  ) async {
    await tester.pumpWidget(app(Kept<int>(0, tabs, width: 400)));
    await tester.tap(find.text('Sound'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Page 1'), findsOneWidget);
    await tester.tap(find.text('Network'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Page 1'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Page 3'), findsOneWidget);
  }, variant: desktop);

  testWidgets('tabs without the room become a pop-up button', (tester) async {
    await tester.pumpWidget(app(Kept<int>(0, tabs, width: 150)));
    expect(find.text('Sound'), findsNothing);
    await tester.tap(find.text('General'), kind: PointerDeviceKind.mouse);
    await after(tester, 400);
    await tester.tap(find.text('Sound').last, kind: PointerDeviceKind.mouse);
    await after(tester, 600);
    expect(find.text('Page 1'), findsOneWidget);
  }, variant: desktop);

  final parts = <String, Widget>{
    'a button': MacOsXButton(onPressed: () {}, child: const Text('OK')),
    'a checkbox': MacOsXCheckbox(
      value: true,
      onChanged: (_) {},
      label: const Text('Show names'),
    ),
    'a radio button': MacOsXRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: (_) {},
      label: const Text('Daily'),
    ),
    'a pop-up button': MacOsXSelect<int>(
      items: const [MacOsXSelectItem(value: 1, label: 'Name')],
      value: 1,
      onChanged: (_) {},
    ),
    'a text field': const MacOsXTextField(),
    'a number field': MacOsXNumberField(value: 1, onChanged: (_) {}),
    'a slider': MacOsXSlider(
      value: .5,
      onChanged: (_) {},
      semanticLabel: 'Speed',
    ),
    'tabs': Builder(
      builder: (context) => MacOsXTabs(
        tabs: const [MacOsXTab(label: 'General')],
        selectedIndex: 0,
        onChanged: (_) {},
        child: const SizedBox(),
      ),
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name has room for a finger', (tester) async {
      await tester.pumpWidget(
        app(SizedBox(key: const Key('part'), width: 200, child: part)),
      );
      expect(
        tester.getSize(find.byKey(const Key('part'))).height,
        greaterThanOrEqualTo(40),
      );
    }, variant: phone);

    testWidgets('$name grows with the text', (tester) async {
      Future<double> height(double scale) async {
        await tester.pumpWidget(
          app(
            SizedBox(key: const Key('part'), width: 200, child: part),
            textScale: scale,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        return tester.getSize(find.byKey(const Key('part'))).height;
      }

      final once = await height(1);
      expect(await height(2), greaterThanOrEqualTo(once + 13));
    }, variant: desktop);
  }

  testWidgets('two lines with a finger leave a button no wider than its '
      'place', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 200,
          child: MacOsXButton(
            onPressed: () {},
            child: const Text('Erase everything on it and begin again'),
          ),
        ),
        textScale: 1.5,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(MacOsXButton)).width, 200);
    expect(
      tester.getSize(find.byType(Text)).height,
      lessThan(tester.getSize(find.byType(MacOsXButton)).height),
    );
  }, variant: phone);
}
