// Menus, pop-up buttons and comboboxes with a mouse, a finger and the keyboard.

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

import 'app.dart';

const Duration _blink = Duration(milliseconds: 300);

Future<TestGesture> _mouse(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: at);
  addTearDown(mouse.removePointer);
  await tester.pump();
  return mouse;
}

Future<void> _to(WidgetTester tester, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

// Whether the menu with [words] is there to be seen.
bool _isShown(WidgetTester tester, String words) {
  final found = find.text(words);
  return found.evaluate().isNotEmpty &&
      tester
          .widgetList<Opacity>(
            find.ancestor(of: found, matching: find.byType(Opacity)),
          )
          .every((opacity) => opacity.opacity == 1);
}

Color _inkOf(WidgetTester tester, String words) =>
    DefaultTextStyle.of(tester.element(find.text(words))).style.color!;

const Color _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

void main() {
  useWholePixels();

  Widget bar(List<String> log) => SizedBox(
    width: 400,
    child: MacOs9MenuBar(
      menus: [
        MacOs9MenuEntry(
          label: 'File',
          children: [
            MacOs9MenuEntry(
              label: 'New Task',
              shortcut: '⌘N',
              onPressed: () => log.add('New Task'),
            ),
            const MacOs9MenuEntry(label: 'Print…'),
          ],
        ),
        MacOs9MenuEntry(
          label: 'View',
          children: [
            MacOs9MenuEntry(
              label: 'Arrange',
              children: [
                MacOs9MenuEntry(
                  label: 'by Date',
                  onPressed: () => log.add('by Date'),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );

  testWidgets('a menu opens as the mouse is pressed, and stays after a click', (
    tester,
  ) async {
    await tester.pumpWidget(app(bar([])));
    final file = tester.getCenter(find.text('File'));
    final mouse = await _mouse(tester, file);
    await mouse.down(file);
    await tester.pump();
    await tester.pump();
    expect(_isShown(tester, 'New Task'), isTrue);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_isShown(tester, 'New Task'), isTrue);
    // The next menu opens as the mouse comes to its name.
    await _to(tester, mouse, tester.getCenter(find.text('View')));
    expect(_isShown(tester, 'Arrange'), isTrue);
    expect(_isShown(tester, 'New Task'), isFalse);
  }, variant: desktop);

  testWidgets('a menu with a sign in the bar is read by its name', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 400,
          child: MacOs9MenuBar(
            menus: [
              MacOs9MenuEntry(
                label: 'Stint',
                icon: const SizedBox.square(key: Key('sign'), dimension: 16),
                children: [
                  MacOs9MenuEntry(label: 'About Stint', onPressed: () {}),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('sign')), findsOneWidget);
    expect(find.text('Stint'), findsNothing);
    expect(find.bySemanticsLabel('Stint'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('sign')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(_isShown(tester, 'About Stint'), isTrue);
  });

  testWidgets('a tap beside an open menu only closes it', (tester) async {
    var chosen = 0, choices = 0;
    for (final menu in [
      MacOs9Menu(
        entries: [MacOs9MenuEntry(label: 'People', onPressed: () => chosen++)],
        builder: (context, anchor) => MacOs9BevelButton(
          onPressed: anchor.toggle,
          child: const Text('Open'),
        ),
      ),
      MacOs9Select<String>(
        value: 'Open',
        onChanged: (_) => chosen++,
        items: const [
          MacOs9SelectItem(value: 'Open', label: 'Open'),
          MacOs9SelectItem(value: 'People', label: 'People'),
        ],
      ),
    ]) {
      var pressed = 0;
      await tester.pumpWidget(
        app(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              menu,
              const SizedBox(width: 200),
              MacOs9Button(
                onPressed: () => pressed++,
                child: const Text('Beside'),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(_isShown(tester, 'People'), isTrue);
      await tester.tap(find.text('Beside'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('People'), findsNothing);
      expect(pressed, 0, reason: '$menu');
      await tester.tap(find.text('Beside'));
      await tester.pumpAndSettle();
      expect(pressed, 1, reason: '$menu');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('People'));
      await tester.pumpAndSettle();
      expect(chosen, ++choices, reason: '$menu');
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: both);

  testWidgets('a press beside a menu of the menu bar only closes it', (
    tester,
  ) async {
    var pressed = 0;
    await tester.pumpWidget(
      app(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar([]),
            const SizedBox(height: 300),
            MacOs9Button(
              onPressed: () => pressed++,
              child: const Text('Beside'),
            ),
          ],
        ),
      ),
    );
    final beside = tester.getCenter(find.text('Beside'));
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    expect(_isShown(tester, 'New Task'), isTrue);
    await tester.tapAt(beside);
    await tester.pumpAndSettle();
    expect(find.text('New Task'), findsNothing);
    expect(pressed, 0);
    await tester.tapAt(beside);
    await tester.pumpAndSettle();
    expect(pressed, 1);
  }, variant: both);

  testWidgets('a click beside a menu closes it at once', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(app(bar(log)));
    await tester.tap(find.text('File'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(390, 300), kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_isShown(tester, 'New Task'), isFalse);
    await tester.pumpAndSettle();
    expect(log, isEmpty);
  }, variant: desktop);

  testWidgets('a command blinks three times before it runs', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(app(bar(log)));
    final file = tester.getCenter(find.text('File'));
    final mouse = await _mouse(tester, file);
    await mouse.down(file);
    await tester.pump();
    await tester.pump();
    await _to(tester, mouse, tester.getCenter(find.text('New Task')));
    expect(_inkOf(tester, 'New Task'), _white);
    await mouse.up();
    final inks = <Color>[];
    for (var step = 0; step < 6; step++) {
      await tester.pump(Duration(milliseconds: step == 0 ? 0 : 50));
      expect(_isShown(tester, 'New Task'), isTrue);
      inks.add(_inkOf(tester, 'New Task'));
      // The name of its menu stays dark.
      expect(_inkOf(tester, 'File'), _white);
      expect(log, isEmpty);
    }
    expect(inks, [_black, _white, _black, _white, _black, _white]);
    await tester.pump(const Duration(milliseconds: 50));
    expect(log, ['New Task']);
    await tester.pumpAndSettle();
    expect(find.text('New Task'), findsNothing);
    expect(_inkOf(tester, 'File'), _black);
  }, variant: desktop);

  testWidgets('with less motion a command runs at once', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(app(bar(log), reduceMotion: true));
    await tester.tap(find.text('File'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Task'), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(log, ['New Task']);
    await tester.pumpAndSettle();
  }, variant: desktop);

  testWidgets('a command runs although its menu is taken away', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(app(bar(log)));
    await tester.tap(find.text('File'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Task'), kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pumpWidget(app(const SizedBox()));
    await tester.pump(_blink);
    expect(log, ['New Task']);
  }, variant: desktop);

  Widget button(List<String> log) => MacOs9Menu(
    entries: [
      MacOs9MenuEntry(label: 'Rename…', onPressed: () => log.add('Rename')),
      const MacOs9MenuEntry(label: 'Share'),
      MacOs9MenuEntry(
        label: 'Move',
        children: [
          MacOs9MenuEntry(label: 'to Top', onPressed: () => log.add('to Top')),
        ],
      ),
    ],
    builder: (context, anchor) =>
        MacOs9BevelButton(onPressed: anchor.toggle, child: const Text('More')),
  );

  testWidgets('a held mouse chooses the row it is let go on', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(app(button(log)));
    final more = tester.getCenter(find.text('More'));
    final mouse = await _mouse(tester, more);
    Future<void> hold() async {
      await mouse.moveTo(more);
      await mouse.down(more);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await hold();
    await _to(tester, mouse, tester.getCenter(find.text('Rename…')));
    expect(_inkOf(tester, 'Rename…'), _white);
    await mouse.up();
    await tester.pump();
    await tester.pump(_blink);
    expect(log, ['Rename']);
    await tester.pumpAndSettle();
    expect(find.text('Rename…'), findsNothing);
    // On a row that is switched off it only closes the menu.
    await hold();
    await _to(tester, mouse, tester.getCenter(find.text('Share')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(log, ['Rename']);
    expect(find.text('Share'), findsNothing);
    // It goes into a submenu, too.
    await hold();
    await _to(tester, mouse, tester.getCenter(find.text('Move')));
    await _to(tester, mouse, tester.getCenter(find.text('to Top')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(log, ['Rename', 'to Top']);
    expect(find.text('Share'), findsNothing);
  }, variant: desktop);

  testWidgets('the menu of a button stays after a click', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(app(button(log)));
    await tester.tap(find.text('More'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_isShown(tester, 'Rename…'), isTrue);
    await tester.tap(find.text('Rename…'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(log, ['Rename']);
    await tester.tap(find.text('More'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Rename…'), findsNothing);
  }, variant: desktop);

  Widget order() => Kept<String>(
    'Name',
    (value, change) => MacOs9Select<String>(
      labelText: 'Sort by:',
      items: [
        for (final name in const ['Date', 'Name', 'Size', 'Kind'])
          MacOs9SelectItem(value: name, label: name, enabled: name != 'Kind'),
      ],
      value: value,
      onChanged: change,
    ),
  );

  testWidgets('a pop-up opens with the current option over the button', (
    tester,
  ) async {
    // Away from the edge of the window, where the menu has room.
    await tester.pumpWidget(
      app(Padding(padding: const EdgeInsets.all(60), child: order())),
    );
    final button = tester.getRect(find.byType(RawButton));
    final mouse = await _mouse(tester, button.center);
    await mouse.down(button.center);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final row = tester.getRect(
      find
          .ancestor(of: find.text('Name').last, matching: find.byType(MetaData))
          .first,
    );
    expect(row.top, button.top + 1);
    expect(row.left, button.left + 1);
    await _to(tester, mouse, tester.getCenter(find.text('Size')));
    await mouse.up();
    await tester.pump();
    // The button keeps its word while the row blinks.
    expect(valueOf<String>(tester), 'Name');
    await tester.pump(_blink);
    expect(valueOf<String>(tester), 'Size');
    await tester.pumpAndSettle();
    expect(find.text('Date'), findsNothing);
  }, variant: desktop);

  testWidgets('the keyboard opens a pop-up and chooses in it', (tester) async {
    await tester.pumpWidget(app(order()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(_inkOf(tester, 'Date'), _black);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(_inkOf(tester, 'Date'), _white);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'Date');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Size'), findsNothing);
    expect(valueOf<String>(tester), 'Date');
  }, variant: desktop);

  testWidgets('the button beside a combobox opens its menu', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<String>(
          '12',
          (value, change) => MacOs9Combobox<String>(
            labelText: 'Size:',
            options: const ['9', '12', '14'],
            value: value,
            onSelected: change,
          ),
        ),
      ),
    );
    final field = tester.getRect(find.byType(MacOs9TextField));
    await tester.tapAt(
      field.centerRight + const Offset(12, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(_isShown(tester, '14'), isTrue);
    await tester.tap(find.text('14'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), '14');
    expect(find.text('9'), findsNothing);
  }, variant: desktop);

  testWidgets('a finger has room on each row, and a tap is enough', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpWidget(app(bar(log)));
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    final row = tester.getSize(
      find
          .ancestor(of: find.text('New Task'), matching: find.byType(MetaData))
          .first,
    );
    expect(row.height, greaterThanOrEqualTo(40));
    await tester.tap(find.text('New Task'));
    await tester.pumpAndSettle();
    expect(log, ['New Task']);
  }, variant: phone);

  testWidgets('a pop-up on a phone opens with a tap', (tester) async {
    await tester.pumpWidget(app(order()));
    await tester.tap(find.byType(RawButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Size'));
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'Size');
  }, variant: phone);
}
