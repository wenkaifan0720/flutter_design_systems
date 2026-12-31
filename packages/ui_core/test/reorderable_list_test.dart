import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

late _HostState _host;

class _HostState extends State<_Host> {
  List<String> items = ['one', 'two', 'three', 'four'];

  @override
  Widget build(BuildContext context) {
    _host = this;
    return RawReorderableList<String>(
      items: items,
      labelOf: (item) => item,
      onReorder: (from, to) => setState(() {
        final item = items.removeAt(from);
        items.insert(to, item);
      }),
      // The bare reference painter: the name, a pressable to focus, and a
      // handle.
      itemBuilder: (context, item, reorder) => SizedBox(
        height: 50,
        child: Row(
          children: [
            Expanded(
              child: RawButton(
                onPressed: () {},
                builder: (context, states, _) => Text(item),
              ),
            ),
            reorder.handle(
              SizedBox(width: 44, height: 44, child: Text('drag $item')),
            ),
          ],
        ),
      ),
    );
  }
}

// The item [label]'s node: the one with the list's move actions.
Finder _item(String label) => find
    .ancestor(
      of: find.text('drag $label'),
      matching: find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.customSemanticsActions != null,
      ),
    )
    .first;

Finder _press(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(RawButton));

Future<void> _alt(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pumpAndSettle();
}

// A list whose handles paint from their states (buildHandle); the states
// each item's face last heard, by item.
final Map<String, Set<WidgetState>> _handleStates = {};

class _StatesHost extends StatefulWidget {
  const _StatesHost();

  @override
  State<_StatesHost> createState() => _StatesHostState();
}

class _StatesHostState extends State<_StatesHost> {
  List<String> items = ['one', 'two', 'three'];

  @override
  Widget build(BuildContext context) => RawReorderableList<String>(
    items: items,
    labelOf: (item) => item,
    onReorder: (from, to) => setState(() {
      final item = items.removeAt(from);
      items.insert(to, item);
    }),
    itemBuilder: (context, item, reorder) => SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(child: Text(item)),
          reorder.buildHandle((context, states, child) {
            _handleStates[item] = states;
            return SizedBox(width: 44, height: 44, child: child);
          }, child: Text('drag $item')),
        ],
      ),
    ),
  );
}

void main() {
  behaviourContract(
    'RawReorderableList',
    build: (c) => const _Host(),
    node: () => _item('two'),
    semantics: isSemantics(
      customActions: const [
        CustomSemanticsAction(label: 'Move to the start'),
        CustomSemanticsAction(label: 'Move up'),
        CustomSemanticsAction(label: 'Move down'),
        CustomSemanticsAction(label: 'Move to the end'),
      ],
    ),
    noDisabledState: 'a list that may not be put in order is a ListView',
    keyboard: (p) async {
      final t = p.tester;
      await p.tabInto(_press('two'));
      t.takeAnnouncements();
      await _alt(t, LogicalKeyboardKey.arrowDown);
      expect(_host.items, ['one', 'three', 'two', 'four']);
      expect(
        t.takeAnnouncements().map((a) => a.message),
        contains('Moved two to position 3 of 4'),
        reason: 'the move is told',
      );
      expect(p.focusIn(_press('two')), isTrue, reason: 'focus moved with it');
      await _alt(t, LogicalKeyboardKey.arrowUp);
      expect(_host.items, ['one', 'two', 'three', 'four']);
      expect(
        semanticsOf(
          t,
          _item('one'),
        ).getSemanticsData().customSemanticsActionIds,
        hasLength(2),
        reason: 'the first item moves only on',
      );
    },
    motion: (p) async {
      await p.tabInto(_press('two'));
      await _alt(p.tester, LogicalKeyboardKey.arrowDown);
    },
  );

  testWidgets('Alt+Down and Alt+Up move the item the keyboard is in, and '
      'focus stays in it', (tester) async {
    await tester.pumpWidget(harness(const _Host()));
    Focus.of(tester.element(find.text('two'))).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();
    await tester.pump();
    expect(_host.items, ['one', 'three', 'two', 'four']);
    expect(Focus.of(tester.element(find.text('two'))).hasPrimaryFocus, isTrue);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();
    await tester.pump();
    expect(_host.items.first, 'two');
  });

  testWidgets('a plain drag grip is keyboard reachable and keeps focus '
      'when its item moves', (tester) async {
    final items = ['Park', 'Market'];
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, update) => RawReorderableList<String>(
            items: List.of(items),
            labelOf: (v) => v,
            onReorder: (from, to) =>
                update(() => items.insert(to, items.removeAt(from))),
            itemBuilder: (_, item, details) => details.handle(Text(item)),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(Focus.of(tester.element(find.text('Park'))).hasPrimaryFocus, isTrue);
    await _alt(tester, LogicalKeyboardKey.arrowDown);
    expect(items, ['Market', 'Park']);
    expect(Focus.of(tester.element(find.text('Park'))).hasPrimaryFocus, isTrue);
  });

  testWidgets('a drag on the handle moves the item', (tester) async {
    await tester.pumpWidget(harness(const _Host()));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('drag one')),
    );
    await tester.pump();
    // 105 px down on 50 px rows: past the third row's middle, short of the
    // fourth's.
    await gesture.moveBy(const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.moveBy(const Offset(0, 25));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_host.items, ['two', 'three', 'one', 'four']);
  });

  testWidgets('a screen reader finds the items where they are drawn as one is '
      'dragged and moved', (tester) async {
    final semantics = tester.ensureSemantics();
    void compare(String when, List<String> items) {
      for (final item in items) {
        final node = tester.getSemantics(find.text('drag $item'));
        expect(
          globalRect(node, tester.view.devicePixelRatio).top,
          closeTo(tester.getTopLeft(find.text('drag $item')).dy, 3),
          reason: '$item, $when',
        );
      }
    }

    await tester.pumpWidget(harness(const _Host()));
    compare('at first', _host.items);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('drag one')),
    );
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await finger.moveBy(const Offset(0, 21));
      await tester.pump(const Duration(milliseconds: 100));
      compare('dragged, $i', ['two', 'three', 'four']);
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(_host.items, ['two', 'three', 'one', 'four']);
    compare('let go', _host.items);
    semantics.dispose();
  });

  testWidgets('a finger that the system takes away moves no item', (
    tester,
  ) async {
    await tester.pumpWidget(harness(const _Host()));
    final finger = await tester.startGesture(
      tester.getCenter(find.text('drag one')),
    );
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await finger.moveBy(const Offset(0, 21));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(_host.items, ['one', 'two', 'three', 'four']);
  });

  for (final (way, kind, from) in [
    ('a mouse', PointerDeviceKind.mouse, 'drag one'),
    ('a finger', PointerDeviceKind.touch, 'one'),
  ]) {
    testWidgets('Escape puts back an item that $way holds, and nothing else '
        'hears it', (tester) async {
      final heard = <KeyEvent>[];
      await tester.pumpWidget(
        harness(
          Focus(
            autofocus: true,
            onKeyEvent: (_, event) {
              heard.add(event);
              return KeyEventResult.ignored;
            },
            child: const _Host(),
          ),
        ),
      );
      await tester.pump();
      Future<TestGesture> hold() async {
        final hand = await tester.startGesture(
          tester.getCenter(find.text(from)),
          kind: kind,
        );
        await tester.pump(const Duration(milliseconds: 600));
        for (var i = 0; i < 5; i++) {
          await hand.moveBy(const Offset(0, 21));
          await tester.pump(const Duration(milliseconds: 100));
        }
        return hand;
      }

      final hand = await hold();
      expect(tester.getTopLeft(find.text('two')).dy, lessThan(40));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(tester.getTopLeft(find.text('one')).dy, lessThan(40));
      expect(tester.getTopLeft(find.text('two')).dy, greaterThan(40));
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
      await hand.moveBy(const Offset(0, 21));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await hand.up();
      await tester.pumpAndSettle();
      expect(_host.items, ['one', 'two', 'three', 'four']);
      expect(heard, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(heard, hasLength(2));

      final again = await hold();
      await again.up();
      await tester.pumpAndSettle();
      expect(_host.items, isNot(['one', 'two', 'three', 'four']));
      if (kind == PointerDeviceKind.mouse) {
        await hand.removePointer();
        await again.removePointer();
      }
    });
  }

  testWidgets('Escape puts back the only item of a list', (tester) async {
    await tester.pumpWidget(
      harness(
        RawReorderableList<String>(
          items: const ['one'],
          labelOf: (item) => item,
          onReorder: (_, _) {},
          itemBuilder: (context, item, reorder) =>
              reorder.handle(SizedBox(height: 50, child: Text(item))),
        ),
      ),
    );
    final at = tester.getTopLeft(find.text('one'));
    final finger = await tester.startGesture(
      tester.getCenter(find.text('one')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await finger.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(find.text('one')), isNot(at));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(tester.getTopLeft(find.text('one')), at);
    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('one')), at);
  });

  testWidgets('after the system took the finger away, Escape is the page\'s '
      'again', (tester) async {
    var heard = 0;
    await tester.pumpWidget(
      harness(
        Focus(
          autofocus: true,
          onKeyEvent: (_, event) {
            heard++;
            return KeyEventResult.ignored;
          },
          child: const _Host(),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('drag one')),
    );
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await finger.moveBy(const Offset(0, 21));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await finger.cancel();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(heard, 2);
  });

  testWidgets('a screen reader moves an item with the list\'s actions', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness(const _Host()));
    final node = tester.getSemantics(find.text('drag three'));
    var target = node;
    while (target.getSemanticsData().customSemanticsActionIds?.isEmpty ??
        true) {
      target = target.parent!;
    }
    final owner = semanticsOwner();
    final toStart = CustomSemanticsAction.getIdentifier(
      const CustomSemanticsAction(label: 'Move to the start'),
    );
    owner.performAction(target.id, SemanticsAction.customAction, toStart);
    await tester.pump();
    expect(_host.items, ['three', 'one', 'two', 'four']);
    semantics.dispose();
  });

  testWidgets("buildHandle: the handle's face hears the keyboard's focus on "
      'it, a pointer over it and a pointer down on it; Alt+Down still moves '
      'the item, the focus going with it', (tester) async {
    _handleStates.clear();
    await tester.pumpWidget(harness(const _StatesHost()));
    expect(_handleStates['one'], isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_handleStates['one'], {WidgetState.focused});
    expect(_handleStates['two'], isEmpty);

    await _alt(tester, LogicalKeyboardKey.arrowDown);
    expect(find.text('drag one'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('drag one')).dy,
      greaterThan(tester.getTopLeft(find.text('drag two')).dy),
      reason: 'moved down one',
    );
    expect(_handleStates['one'], {WidgetState.focused});

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('drag three')));
    await tester.pump();
    expect(_handleStates['three'], {WidgetState.hovered});
    await mouse.down(tester.getCenter(find.text('drag three')));
    await tester.pump();
    expect(_handleStates['three'], {WidgetState.hovered, WidgetState.pressed});
    await mouse.up();
    await tester.pump();
    expect(_handleStates['three'], {WidgetState.hovered});
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(_handleStates['three'], isEmpty);
  });
}
