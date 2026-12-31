// Enter and Space held down on a control: the control acts once, whatever pace
// the keyboard repeats at. Arrow keys go on with each repeat.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _enter = LogicalKeyboardKey.enter, _space = LogicalKeyboardKey.space;

Future<void> _hold(WidgetTester t, LogicalKeyboardKey key) async {
  await t.sendKeyDownEvent(key);
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 40));
    await t.sendKeyRepeatEvent(key);
  }
  await t.sendKeyUpEvent(key);
  await t.pump();
}

Future<void> _tab(WidgetTester t) async {
  await t.sendKeyEvent(LogicalKeyboardKey.tab);
  await t.pump();
}

void main() {
  for (final role in RawButtonRole.values) {
    testWidgets('a held key presses a ${role.name} once', (t) async {
      var pressed = 0;
      await t.pumpWidget(
        harness(
          // A menu row stands in a menu for a screen reader, which this is not.
          ExcludeSemantics(
            child: RawButton(
              role: role,
              onPressed: () => pressed++,
              semanticLabel: 'Send',
              builder: (context, states, _) =>
                  const SizedBox.square(dimension: 44),
            ),
          ),
        ),
      );
      await _tab(t);
      await _hold(t, _space);
      expect(pressed, 1, reason: 'Space');
      await _hold(t, _enter);
      expect(pressed, 2, reason: 'Enter, and a second press is one more');
    });
  }

  testWidgets('a key held as a button takes the focus does not press it', (
    t,
  ) async {
    final sent = <String>[];
    final second = FocusNode();
    addTearDown(second.dispose);
    Widget button(String name, VoidCallback press, [FocusNode? node]) =>
        RawButton(
          focusNode: node,
          onPressed: press,
          builder: (context, states, _) =>
              SizedBox(height: 44, child: Text(name)),
        );
    await t.pumpWidget(
      harness(
        Column(
          children: [
            button('Ask', () {
              sent.add('Ask');
              second.requestFocus();
            }),
            button('Delete', () => sent.add('Delete'), second),
          ],
        ),
      ),
    );
    await _tab(t);
    await _hold(t, _enter);
    expect(second.hasPrimaryFocus, isTrue);
    expect(sent, ['Ask']);
    await _hold(t, _enter);
    expect(sent, ['Ask', 'Delete']);
  });

  testWidgets("a control's own RawPressAction runs once for a held key", (
    t,
  ) async {
    var pressed = 0;
    await t.pumpWidget(
      harness(
        FocusableActionDetector(
          actions: {
            ActivateIntent: RawPressAction<ActivateIntent>(() => pressed++),
          },
          child: const SizedBox.square(dimension: 44),
        ),
      ),
    );
    await _tab(t);
    await _hold(t, _space);
    await _hold(t, _enter);
    expect(pressed, 2);
    // With no key at all, as from a shortcut of the app.
    final at = t.element(find.byType(SizedBox).first);
    Actions.invoke(at, const ActivateIntent());
    expect(pressed, 3);
  });

  testWidgets('the plus of a stepper goes on while the key is held', (t) async {
    var value = 0;
    await t.pumpWidget(
      harness(
        RawStepButtons(
          child: RawButton(
            onPressed: () => value++,
            semanticLabel: 'More',
            builder: (context, states, _) =>
                const SizedBox.square(dimension: 44),
          ),
        ),
      ),
    );
    await _tab(t);
    await _hold(t, _space);
    expect(value, 11);
  });

  testWidgets('a held key scrolls nothing round the button it presses', (
    t,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    var pressed = 0;
    await t.pumpWidget(
      harness(
        Shortcuts(
          // As an app in a browser has it.
          shortcuts: const {
            SingleActivator(_space): PrioritizedIntents(
              orderedIntents: [
                ActivateIntent(),
                ScrollIntent(
                  direction: AxisDirection.down,
                  type: ScrollIncrementType.page,
                ),
              ],
            ),
          },
          child: SizedBox(
            height: 300,
            child: ListView(
              controller: scroll,
              children: [
                RawButton(
                  onPressed: () => pressed++,
                  builder: (context, states, _) => const SizedBox(height: 44),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    await _tab(t);
    await _hold(t, _space);
    await t.pumpAndSettle();
    expect((pressed, scroll.offset), (1, 0));
  });

  testWidgets('a calendar for several days turns a day once, and an arrow '
      'goes on', (t) async {
    final days = RawCalendarController(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      initialMonth: DateTime(2026, 7),
      mode: RawCalendarMode.multiple,
    );
    addTearDown(days.dispose);
    var chosen = 0;
    await t.pumpWidget(
      harness(
        SizedBox(
          width: 340,
          child: RawCalendarDatePicker(
            controller: days,
            onChanged: (_) => chosen++,
            headerBuilder: (context, header) => Text(header.label),
            dayBuilder: (context, day, states) => Text('${day.date.day}'),
          ),
        ),
      ),
    );
    await _tab(t);
    await _hold(t, _space);
    expect((chosen, days.selectedDates.length), (1, 1));
    await _hold(t, _enter);
    expect((chosen, days.selectedDates.length), (2, 0));
    final from = days.focusedDay;
    await _hold(t, LogicalKeyboardKey.arrowDown);
    expect(days.focusedDay.difference(from).inDays, 77);
  });

  testWidgets('a tree opens and selects a node once', (t) async {
    final files = RawTreeController<String>(
      roots: const ['lib', 'test'],
      childrenOf: (node) => node == 'lib' ? const ['main.dart'] : const [],
      multiSelectionEnabled: true,
    );
    addTearDown(files.dispose);
    final opened = <String>[];
    Widget tree({ValueChanged<String>? onActivate}) => harness(
      RawTree<String>(
        controller: files,
        labelOf: (node) => node,
        onActivate: onActivate,
        rowBuilder: (context, item) =>
            SizedBox(height: 44, child: Text(item.row.node)),
      ),
    );
    await t.pumpWidget(tree());
    await _tab(t);
    await _hold(t, _enter);
    expect(files.isExpanded('lib'), isTrue);
    await _hold(t, _space);
    expect(files.isSelected('lib'), isTrue);
    await t.pumpWidget(tree(onActivate: opened.add));
    await _hold(t, _enter);
    expect(opened, ['lib']);
  });

  testWidgets('a table opens a row once and selects it once', (t) async {
    final rows = RawDataTableController<int>(
      rows: const [1, 2, 3],
      columns: const [RawDataColumn(id: 'n', label: 'Number')],
      rowKey: (row) => row,
    );
    addTearDown(rows.dispose);
    final opened = <int>[];
    var told = 0;
    rows.addListener(() => told++);
    await t.pumpWidget(
      harness(
        RawDataTable<int>(
          controller: rows,
          onActivate: opened.add,
          headerBuilder: (context, column, sort, states) =>
              const SizedBox(height: 44),
          cellBuilder: (context, row, column) => Text('$row'),
          rowBuilder: (context, row, cells) =>
              SizedBox(height: 44, child: Row(children: cells)),
        ),
      ),
    );
    for (var i = 0; i < 4 && opened.isEmpty; i++) {
      await _tab(t);
      await _hold(t, _enter);
    }
    expect(opened, [1]);
    await _hold(t, _space);
    expect(rows.selectedRows, [1]);
    told = 0;
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await _hold(t, _space);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect((rows.selectedRows.length, told), (2, 1));
  });

  testWidgets('a date field is done once', (t) async {
    var done = 0;
    await t.pumpWidget(
      harness(
        RawDateField(
          value: DateTime(2026, 7, 16),
          semanticLabel: 'Due',
          onChanged: (_) {},
          onEditingComplete: () => done++,
          segmentBuilder: (context, segment) => Text(segment.text),
        ),
      ),
    );
    await _tab(t);
    await _hold(t, _enter);
    expect(done, 1);
  });
}
