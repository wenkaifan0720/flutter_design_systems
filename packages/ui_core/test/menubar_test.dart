import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

final List<String> _ran = [];
final Map<String, Set<WidgetState>> _states = {};

List<RawMenuEntry> _menus() => [
  RawMenuEntry(
    label: 'File',
    children: [
      RawMenuEntry(label: 'New', onPressed: () => _ran.add('new')),
      RawMenuEntry(
        label: 'Open recent',
        children: [
          RawMenuEntry(label: 'a.txt', onPressed: () => _ran.add('a')),
          RawMenuEntry(label: 'b.txt', onPressed: () => _ran.add('b')),
        ],
      ),
      const RawMenuEntry.divider(),
      RawMenuEntry(label: 'Quit', onPressed: () => _ran.add('quit')),
    ],
  ),
  RawMenuEntry(
    label: 'Edit',
    children: [RawMenuEntry(label: 'Undo', onPressed: () => _ran.add('undo'))],
  ),
  RawMenuEntry(
    label: 'View',
    children: [
      RawMenuEntry(
        label: 'Ruler',
        checked: true,
        onPressed: () => _ran.add('ruler'),
      ),
    ],
  ),
];

// The bare reference painter: labelled rows in a grey panel.
Widget _bar({TextDirection direction = TextDirection.ltr}) =>
    harness(_view(), textDirection: direction);

Widget _view() => Align(
  alignment: Alignment.topLeft,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RawMenuBar(
        menus: _menus(),
        itemBuilder: (context, entry, level, states) {
          _states[entry.label] = states;
          return SizedBox(
            width: level == RawMenuLevel.bar ? 60 : 160,
            height: 44,
            child: Text(entry.label),
          );
        },
        surfaceBuilder: (context, info, items) => ColoredBox(
          color: const Color(0xFFEEEEEE),
          child: Column(mainAxisSize: MainAxisSize.min, children: items),
        ),
      ),
      // A control after the bar, to tab out to.
      Focus(child: plainFace('after')),
    ],
  ),
);

bool _lit(String label) =>
    _states[label]?.contains(WidgetState.focused) ?? false;

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void _keyboard() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

void main() {
  setUp(() {
    _ran.clear();
    _states.clear();
  });

  SemanticsData item(WidgetTester t, String label) =>
      t.getSemantics(find.text(label)).getSemanticsData();

  behaviourContract(
    'RawMenuBar',
    build: (c) => _view(),
    node: () => find.bySemanticsLabel('Menu bar'),
    semantics: isSemantics(label: 'Menu bar'),
    noDisabledState:
        'a bar is never disabled; each entry is (RawMenuEntry.enabled)',
    keyboard: (p) async {
      final t = p.tester;
      await p.tabInto(p.node);
      expect(
        t.getSemantics(find.text('File')),
        isSemantics(
          label: 'File',
          isFocused: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      await p.key(LogicalKeyboardKey.arrowRight);
      expect(item(t, 'Edit').flagsCollection.isFocused, Tristate.isTrue);
      await p.key(LogicalKeyboardKey.arrowLeft);
      await p.key(LogicalKeyboardKey.arrowDown);
      expect(item(t, 'File').flagsCollection.isExpanded, Tristate.isTrue);
      expect(item(t, 'New').flagsCollection.isFocused, Tristate.isTrue);
      await p.key(LogicalKeyboardKey.escape);
      expect(find.text('New'), findsNothing);
      expect(item(t, 'File').flagsCollection.isFocused, Tristate.isTrue);
      await p.tab();
      expect(p.focusIn(), isFalse, reason: 'one tab stop: Tab leaves the bar');
    },
    rtl: (p) async {
      await p.tabInto(p.node);
      await p.key(LogicalKeyboardKey.arrowLeft);
      expect(
        item(p.tester, 'Edit').flagsCollection.isFocused,
        Tristate.isTrue,
        reason: 'Left moves along the bar, right to left',
      );
    },
    motion: (p) async {
      await p.tabInto(p.node);
      await p.key(LogicalKeyboardKey.arrowDown);
      expect(find.text('New'), findsOneWidget);
    },
  );

  test('an entry is not destructive unless it says so; a divider never is', () {
    expect(const RawMenuEntry(label: 'Rename').isDestructiveAction, isFalse);
    expect(const RawMenuEntry.divider().isDestructiveAction, isFalse);
    expect(
      const RawMenuEntry(
        label: 'Delete',
        isDestructiveAction: true,
      ).isDestructiveAction,
      isTrue,
    );
  });

  testWidgets('a destructive entry reaches the look to set in its tone, and is '
      'pressed and read as any other', (tester) async {
    final tones = <String, bool>{};
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: RawMenuBar(
            menus: [
              RawMenuEntry(
                label: 'Task',
                children: [
                  RawMenuEntry(
                    label: 'Rename',
                    onPressed: () => _ran.add('rename'),
                  ),
                  RawMenuEntry(
                    label: 'Delete',
                    isDestructiveAction: true,
                    onPressed: () => _ran.add('delete'),
                  ),
                ],
              ),
            ],
            itemBuilder: (context, entry, level, states) {
              tones[entry.label] = entry.isDestructiveAction;
              return SizedBox(width: 160, height: 44, child: Text(entry.label));
            },
            surfaceBuilder: (context, info, items) =>
                Column(mainAxisSize: MainAxisSize.min, children: items),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Task'));
    await tester.pumpAndSettle();
    expect(tones, {'Task': false, 'Rename': false, 'Delete': true});
    final rename = item(tester, 'Rename');
    final delete = item(tester, 'Delete');
    expect(delete.flagsCollection, rename.flagsCollection);
    expect(delete.hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(_ran, ['delete']);
  });

  testWidgets('one tab stop; Right moves along the bar; Down opens a menu at '
      'its first item; Escape closes it and focus is back on the bar', (
    tester,
  ) async {
    _keyboard();
    await tester.pumpWidget(_bar());
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_lit('File'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_lit('Edit'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(find.text('New'), findsOneWidget);
    expect(_lit('New'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_lit('Open recent'), isTrue);
    await _key(tester, LogicalKeyboardKey.end);
    expect(_lit('Quit'), isTrue, reason: 'the divider is not a stop');
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('New'), findsNothing);
    expect(_lit('File'), isTrue);
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_lit('File'), isFalse, reason: 'Tab leaves the bar');
  });

  testWidgets('only the active menu is selected during overlapping fades', (
    tester,
  ) async {
    await tester.pumpWidget(_bar());
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    for (final (key, active) in [
      (LogicalKeyboardKey.arrowRight, 'Edit'),
      (LogicalKeyboardKey.arrowLeft, 'File'),
      (LogicalKeyboardKey.escape, ''),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      for (final name in ['File', 'Edit', 'View']) {
        expect(
          _states[name]!.contains(WidgetState.selected),
          name == active,
          reason: '$name while $active is open',
        );
      }
    }
    await tester.pumpAndSettle();
  });

  testWidgets('in a menu, a typed letter goes to the next item it starts; '
      'letters typed in a run spell the start', (tester) async {
    _keyboard();
    await tester.pumpWidget(_bar());
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_lit('New'), isTrue);
    Future<void> pause() => tester.pump(const Duration(seconds: 1));
    await _key(tester, LogicalKeyboardKey.keyQ);
    expect(_lit('Quit'), isTrue);
    await pause();
    await _key(tester, LogicalKeyboardKey.keyN);
    expect(_lit('New'), isTrue, reason: 'round past the end');
    await pause();
    await _key(tester, LogicalKeyboardKey.keyO);
    expect(_lit('Open recent'), isTrue);
    await _key(tester, LogicalKeyboardKey.keyP);
    expect(_lit('Open recent'), isTrue, reason: '"op" still fits it');
    await pause();
    await _key(tester, LogicalKeyboardKey.keyO);
    expect(_lit('Open recent'), isTrue, reason: 'the only item O starts');
    await pause();
    await _key(tester, LogicalKeyboardKey.keyZ);
    expect(_lit('Open recent'), isTrue, reason: 'no item: it stays');
    await pause();
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_lit('a.txt'), isTrue);
    await _key(tester, LogicalKeyboardKey.keyB);
    expect(_lit('b.txt'), isTrue, reason: 'a submenu types for itself');
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('Right opens a submenu, Left closes it; Right on a command '
      'goes to the next menu; Enter runs an item and closes all', (
    tester,
  ) async {
    _keyboard();
    await tester.pumpWidget(_bar());
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.enter);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_lit('a.txt'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(find.text('a.txt'), findsNothing);
    expect(_lit('Open recent'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(find.text('New'), findsNothing);
    expect(_lit('Undo'), isTrue, reason: 'the Edit menu opened');
    await _key(tester, LogicalKeyboardKey.enter);
    expect(_ran, ['undo']);
    expect(find.text('Undo'), findsNothing);
    expect(_lit('Edit'), isTrue);
  });

  testWidgets('a submenu closes once the pointer is on another command, and '
      'not on its way across it', (tester) async {
    await tester.pumpWidget(_bar());
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('File')));
    Future<void> over(String item, int wait) async {
      await mouse.moveTo(tester.getCenter(find.text(item)));
      await tester.pump(Duration(milliseconds: wait));
      await tester.pumpAndSettle();
    }

    await over('Open recent', 400);
    expect(find.text('a.txt'), findsOneWidget);
    await mouse.moveTo(tester.getCenter(find.text('Quit')));
    await tester.pump(const Duration(milliseconds: 200));
    await over('b.txt', 400);
    expect(find.text('a.txt'), findsOneWidget);
    await over('Quit', 400);
    expect(find.text('a.txt'), findsNothing);
    expect(find.text('Quit'), findsOneWidget);

    // The keys go on from the pointer's place.
    await over('Open recent', 400);
    await mouse.moveTo(tester.getCenter(find.text('New')));
    await tester.pump(const Duration(milliseconds: 100));
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_lit('a.txt'), isTrue);
  });

  testWidgets('with a menu open, a pointer over another top item opens it; '
      'a tap outside closes it', (tester) async {
    await tester.pumpWidget(_bar());
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('File')));
    await mouse.moveTo(tester.getCenter(find.text('View')));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);
    expect(find.text('Ruler'), findsOneWidget);
    await tester.tapAt(const Offset(700, 500));
    await tester.pumpAndSettle();
    expect(find.text('Ruler'), findsNothing);
  });

  testWidgets('pointer handoff selects one title, leaving clears the '
      'highlight, and the open menu still takes keys', (tester) async {
    _keyboard();
    await tester.pumpWidget(_bar());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('File')));
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    await mouse.moveTo(tester.getCenter(find.text('Edit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_states['File'], isNot(contains(WidgetState.selected)));
    expect(_states['Edit'], contains(WidgetState.selected));
    await mouse.moveTo(tester.getCenter(find.text('Undo')));
    await tester.pumpAndSettle();
    expect(_states['Edit'], contains(WidgetState.selected));
    await mouse.moveTo(const Offset(700, 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_states['Edit'], isNot(contains(WidgetState.selected)));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    expect(item(tester, 'Edit').flagsCollection.isExpanded, Tristate.isTrue);
    expect(_states['Undo'], isNot(contains(WidgetState.hovered)));
    expect(_states['Undo'], isNot(contains(WidgetState.focused)));
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_lit('Undo'), isTrue);
    expect(_states['Edit'], contains(WidgetState.selected));
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('right to left: Left moves along the bar; a screen reader '
      'hears expanded menus and checked items', (tester) async {
    _keyboard();
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_bar(direction: TextDirection.rtl));
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(_lit('Edit'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(
      tester.getSemantics(find.text('View')),
      isSemantics(label: 'View', isExpanded: true),
    );
    expect(
      tester.getSemantics(find.text('Ruler')),
      isSemantics(label: 'Ruler', isChecked: true),
    );
    semantics.dispose();
  });

  testWidgets('Enter held since it opened a menu runs none of its commands', (
    tester,
  ) async {
    var deleted = 0;
    await tester.pumpWidget(
      harness(
        RawMenuBar(
          menus: [
            RawMenuEntry(
              label: 'File',
              children: [
                RawMenuEntry(label: 'Delete', onPressed: () => deleted++),
              ],
            ),
          ],
          itemBuilder: (context, entry, level, states) => Text(entry.label),
          surfaceBuilder: (context, info, items) => Column(children: items),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 33));
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(find.text('Delete'), findsOneWidget);
    expect(deleted, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(deleted, 1);
  });
}
