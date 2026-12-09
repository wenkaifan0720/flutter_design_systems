import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_parts.dart' show StudioControlLamp;
import 'package:studio_ui/studio_ui.dart';

import 'support/painted.dart';

// The state audit's findings on Studio: the docs promise a lamp warming up
// under a pointer, and the look drew it at a seventh of the keyboard's light
// or not at all. Under a pointer a part's own keyboard light now warms part
// of the way: a key's edge light, a legend, a row's slot; a row of an open
// list lights as the keyboard lights it.

const _frame = ValueKey('frame');
const _away = Offset(799, 599);

// The whole screen is the frame, so a menu over the page is in the shot.
Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => RepaintBoundary(
  key: _frame,
  child: StudioApp(
    brightness: brightness,
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: direction,
      child: Builder(
        builder: (context) => ColoredBox(
          color: StudioTheme.of(context).colors.panel,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [child],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void _oneToOne(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<Uint8List> _shot(WidgetTester tester) =>
    paintedPixels(tester, find.byKey(_frame));

/// How many pixels of [box] moved more than 8 levels between two shots of the
/// screen, how far they moved in all, and the most.
({int moved, int total, int most}) _moved(
  Uint8List rest,
  Uint8List now,
  Rect box,
) {
  var moved = 0;
  var total = 0;
  var most = 0;
  for (var y = box.top.floor(); y < box.bottom.ceil(); y++) {
    if (y < 0 || y >= 600) continue;
    for (var x = box.left.floor(); x < box.right.ceil(); x++) {
      if (x < 0 || x >= 800) continue;
      final i = 4 * (y * 800 + x);
      var move = 0;
      for (var k = 0; k < 3; k++) {
        final d = (rest[i + k] - now[i + k]).abs();
        total += d;
        if (d > move) move = d;
      }
      if (move > 8) moved++;
      if (move > most) most = move;
    }
  }
  return (moved: moved, total: total, most: most);
}

/// A part whose edge light answers the pointer: what builds it and where a
/// pointer finds it.
typedef _Part = ({String name, Widget Function() build, Finder Function() at});

final _edgeLit = <_Part>[
  (
    name: 'an icon key',
    build: () => StudioIconButton(
      icon: const Text('+'),
      tooltip: 'Add',
      onPressed: () {},
    ),
    at: () => find.byType(StudioIconButton),
  ),
  (
    name: 'the lit key',
    build: () => StudioButton.lit(const Text('Save'), onPressed: () {}),
    at: () => find.byType(StudioButton),
  ),
  (
    name: 'a chip',
    build: () => StudioChip(
      label: const Text('Saved'),
      selected: false,
      onSelected: (_) {},
    ),
    at: () => find.byType(StudioChip),
  ),
  (
    name: 'a link',
    build: () => StudioLink(const Text('Guide'), onPressed: () {}),
    at: () => find.byType(StudioLink),
  ),
  (
    name: 'a disclosure',
    build: () => const StudioDisclosure(
      title: Text('Pickup'),
      child: Text('At the front desk.'),
    ),
    at: () => find.byType(StudioDisclosure),
  ),
  (
    name: 'a checkbox',
    build: () => StudioCheckbox(
      semanticLabel: 'Receipt',
      value: false,
      onChanged: (_) {},
    ),
    at: () => find.byType(StudioCheckbox),
  ),
];

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      final mode = '${brightness.name}, ${direction.name}';
      for (final part in _edgeLit) {
        testWidgets("${part.name}'s light warms under a pointer, short of "
            "the keyboard's ($mode)", (tester) async {
          _oneToOne(tester);
          await tester.pumpWidget(
            _app(part.build(), brightness: brightness, direction: direction),
          );
          await tester.pumpAndSettle();
          final box = tester.getRect(part.at()).inflate(6);
          final rest = await _shot(tester);
          final mouse = await _mouse(tester);
          await mouse.moveTo(box.center);
          await tester.pumpAndSettle();
          final warm = await _shot(tester);
          final hover = _moved(rest, warm, box);
          expect(hover.moved, greaterThan(20), reason: 'pointer: $hover');
          expect(hover.most, greaterThan(30), reason: 'pointer: $hover');

          await mouse.down(box.center);
          await tester.pumpAndSettle();
          final held = await _shot(tester);
          expect(
            _moved(warm, held, box).moved,
            greaterThan(20),
            reason: 'a press reads apart from the pointer',
          );
          await mouse.moveTo(_away);
          await mouse.up();
          await tester.pumpAndSettle();

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          final lit = _moved(rest, await _shot(tester), box);
          expect(
            hover.total,
            lessThan(lit.total),
            reason: 'pointer $hover, keyboard $lit',
          );
        });
      }
    }

    // The radio's keyboard light was its lamp alone, which is also how a chosen
    // radio reads; its edge now lights with the keyboard on it, as a
    // checkbox's does, and it is that edge a pointer warms.
    testWidgets("an unchosen radio's edge lights with the keyboard on it "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioRadio<int>(
            value: 1,
            groupValue: 0,
            semanticLabel: 'Stereo',
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final key = tester.getRect(find.byType(StudioRadio<int>));
      final lamp = Rect.fromCenter(center: key.center, width: 12, height: 12);
      final rest = await _shot(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final lit = await _shot(tester);
      final all = _moved(rest, lit, key.inflate(4));
      final inLamp = _moved(rest, lit, lamp);
      expect(
        all.moved - inLamp.moved,
        greaterThan(40),
        reason: 'round the lamp: all $all, the lamp $inLamp',
      );
    });

    testWidgets("a key's legend warms under a pointer (${brightness.name})", (
      tester,
    ) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioButton(const Text('Reset'), onPressed: () {}),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final box = tester.getRect(find.text('Reset'));
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final hover = _moved(rest, await _shot(tester), box);
      expect(hover.most, greaterThan(30), reason: '$hover');
    });

    testWidgets('a pointer never lights a lamp: half lit would read as half '
        'on (${brightness.name})', (tester) async {
      _oneToOne(tester);
      Widget lamp(Set<WidgetState> states) => _app(
        StudioControlLamp(on: false, states: states),
        brightness: brightness,
      );
      await tester.pumpWidget(lamp(const {}));
      await tester.pumpAndSettle();
      final rest = await _shot(tester);
      await tester.pumpWidget(lamp(const {WidgetState.hovered}));
      await tester.pumpAndSettle();
      expect(await _shot(tester), rest);
      await tester.pumpWidget(lamp(const {WidgetState.focused}));
      await tester.pumpAndSettle();
      expect(await _shot(tester), isNot(rest));
    });

    testWidgets("an open menu's row lights its legend under a pointer "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioMenu(
            semanticLabel: 'Sort files',
            items: [
              for (final sort in ['Name', 'Date'])
                StudioMenuItem(label: Text(sort), onPressed: () {}),
            ],
            builder: (_, toggle, open) =>
                StudioButton(const Text('Sort files'), onPressed: toggle),
          ),
          brightness: brightness,
        ),
      );
      await tester.tap(find.text('Sort files'));
      await tester.pumpAndSettle();
      final box = tester.getRect(find.text('Date'));
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final hover = _moved(rest, await _shot(tester), box);
      expect(hover.most, greaterThan(40), reason: '$hover');
    });

    testWidgets("an open select's row lights its legend under a pointer "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioSelect<String>(
            labelText: 'Paper size',
            value: 'A4',
            items: const [
              StudioSelectItem(value: 'A4', label: 'A4'),
              StudioSelectItem(value: 'A5', label: 'A5'),
            ],
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.tap(find.text('A4'));
      await tester.pumpAndSettle();
      final box = tester.getRect(find.text('A5'));
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final hover = _moved(rest, await _shot(tester), box);
      expect(hover.most, greaterThan(40), reason: '$hover');
    });

    testWidgets('a list row starts into its slot under a pointer; a press '
        'sinks it home (${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioListTile(
            title: const Text('Route change'),
            subtitle: const Text('Unread'),
            onTap: () {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final box = tester.getRect(find.byType(StudioListTile));
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final hover = _moved(rest, await _shot(tester), box);
      await mouse.down(box.center);
      await tester.pumpAndSettle();
      final held = _moved(rest, await _shot(tester), box);
      await mouse.up();
      expect(hover.moved, greaterThan(300), reason: 'pointer: $hover');
      expect(
        held.total,
        greaterThan(hover.total * 1.3),
        reason: 'held $held, pointer $hover',
      );
    });

    testWidgets("an unlit tab's legend warms under a pointer "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioTabBar(
            tabs: const [Text('Overview'), Text('Activity')],
            selectedIndex: 0,
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final box = tester.getRect(find.text('Activity'));
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final hover = _moved(rest, await _shot(tester), box);
      expect(hover.most, greaterThan(30), reason: '$hover');
      expect(hover.moved, greaterThan(40), reason: '$hover');
    });

    testWidgets('a page lamp takes a ring under a pointer and a whole one '
        'held (${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioPageDots(count: 3, index: 0, onChanged: (_) {}),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final all = tester.getRect(find.byType(StudioPageDots));
      final box = Rect.fromCenter(center: all.center, width: 24, height: 24);
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final hover = _moved(rest, await _shot(tester), box);
      await mouse.down(box.center);
      await tester.pumpAndSettle();
      final held = _moved(rest, await _shot(tester), box);
      await mouse.moveTo(_away);
      await mouse.up();
      expect(hover.moved, greaterThan(20), reason: 'pointer: $hover');
      expect(
        held.total,
        greaterThan(hover.total * 1.3),
        reason: 'held $held, pointer $hover',
      );
    });

    testWidgets("a calendar's day warms under a pointer "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          StudioCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            selectedDate: DateTime(2026, 11, 12),
            onDateChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final box = tester.getRect(find.text('20')).inflate(12);
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final hover = _moved(rest, await _shot(tester), box);
      expect(hover.moved, greaterThan(20), reason: '$hover');
      expect(hover.most, greaterThan(30), reason: '$hover');
    });

    testWidgets("a table's page check sinks under a press "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      final stock = StudioTableController<(String, int)>(
        rows: const [('Ink', 12), ('Paper', 4)],
        rowKey: (item) => item.$1,
        columns: [
          StudioDataColumn(id: 'item', label: 'Item', sortKey: (i) => i.$1),
        ],
      );
      addTearDown(stock.dispose);
      await tester.pumpWidget(
        _app(
          StudioDataTable<(String, int)>(
            controller: stock,
            selectable: true,
            cell: (item, column) => item.$1,
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final check = find.bySemanticsLabel('Choose the page');
      final box = tester.getRect(check);
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(box.center);
      await tester.pumpAndSettle();
      final warm = await _shot(tester);
      expect(_moved(rest, warm, box).moved, greaterThan(20));
      await mouse.down(box.center);
      await tester.pumpAndSettle();
      final held = _moved(rest, await _shot(tester), box);
      await mouse.moveTo(_away);
      await mouse.up();
      expect(held.moved, greaterThan(100), reason: 'held: $held');
    });
  }
}
