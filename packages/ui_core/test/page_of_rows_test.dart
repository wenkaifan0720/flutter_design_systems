import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/page_of_rows.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// Page Up and Page Down in a table and in the lists that open: by as many rows
// as show, less one.
void main() {
  setUp(_lit.clear);

  test('a page on ends at the first or the last row that can be used', () {
    int? on(int from, int by, {Set<int> off = const {}}) =>
        rowAPageOn(from, by, count: 10, isEnabled: (i) => !off.contains(i));
    expect(on(0, 4), 4);
    expect(on(4, -4), 0);
    expect(on(7, 4), 9);
    expect(on(2, -4), 0);
    expect(on(0, 4, off: {4, 5}), 6, reason: 'further on');
    expect(on(0, 9, off: {9}), 8, reason: 'none further on: back');
    expect(on(3, -4, off: {0}), 1);
    expect(on(0, 4, off: {for (var i = 0; i < 10; i++) i}), isNull);
    expect(rowAPageOn(0, 1, count: 0, isEnabled: (_) => true), isNull);
  });

  testWidgets('in a table a page keeps one row from before in view, and every '
      'key scrolls to its row', (tester) async {
    final c = RawDataTableController<String>(
      rows: [for (var i = 0; i < 60; i++) 'Row $i'],
      columns: const [RawDataColumn(id: 'name', label: 'Name')],
      rowKey: (row) => row,
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      harness(
        _box(
          height: 480,
          child: SingleChildScrollView(
            child: RawDataTable<String>(
              controller: c,
              headerBuilder: (context, column, sort, states) =>
                  SizedBox(height: 44, child: Text(column.label)),
              cellBuilder: (context, row, column) => Text(row),
              rowBuilder: (context, row, cells) {
                _lit[row.row] = row.states;
                return SizedBox(
                  key: ValueKey(row.row),
                  height: 44,
                  child: Row(children: cells),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_litRow(), 'Row 0');

    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Row 8', reason: 'nine show whole under the heading');
    _expectInView(tester, ['Row 0', 'Row 8']);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_litRow(), 'Row 9');
    _expectInView(tester, ['Row 9']);
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Row 18', reason: 'ten show whole now');
    _expectInView(tester, ['Row 9', 'Row 18']);
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(_litRow(), 'Row 9');
    _expectInView(tester, ['Row 9', 'Row 18']);

    await _press(tester, LogicalKeyboardKey.end);
    expect(_litRow(), 'Row 59');
    _expectInView(tester, ['Row 59']);
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Row 59');
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(_litRow(), 'Row 50');
    await _press(tester, LogicalKeyboardKey.home);
    expect(_litRow(), 'Row 0');
    _expectInView(tester, ['Row 0']);
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(_litRow(), 'Row 0');
  }, variant: _desktops);

  testWidgets('a table that is wider than its view stays where it was scrolled '
      'to the side', (tester) async {
    final side = ScrollController();
    addTearDown(side.dispose);
    final c = RawDataTableController<String>(
      rows: [for (var i = 0; i < 60; i++) 'Row $i'],
      columns: const [RawDataColumn(id: 'name', label: 'Name')],
      rowKey: (row) => row,
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      harness(
        _box(
          height: 480,
          width: 300,
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              controller: side,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 900,
                child: RawDataTable<String>(
                  controller: c,
                  headerBuilder: (context, column, sort, states) =>
                      SizedBox(height: 44, child: Text(column.label)),
                  cellBuilder: (context, row, column) => Text(row),
                  rowBuilder: (context, row, cells) {
                    _lit[row.row] = row.states;
                    return SizedBox(
                      key: ValueKey(row.row),
                      height: 44,
                      child: Row(children: cells),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    side.jumpTo(120);
    await _press(tester, LogicalKeyboardKey.pageDown);
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Row 16');
    _expectInView(tester, ['Row 8', 'Row 16']);
    expect(side.offset, 120);
  });

  testWidgets("a select's list goes a page on from the highlighted option", (
    tester,
  ) async {
    final options = [for (var i = 0; i < 40; i++) 'Option $i'];
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: RawSelect<String>(
            options: options,
            value: 'Option 2',
            onChanged: (_) {},
            isOptionEnabled: (option) => option != 'Option 10',
            presentation: RawSelectPresentation.popover(
              surfaceBuilder: (context, info, menu) =>
                  SizedBox(height: 330, child: menu.buildList(context)),
            ),
            fieldBuilder: (context, field) => RawButton(
              focusNode: field.focusNode,
              onPressed: field.toggle,
              builder: (context, states, _) => plainFace(field.label ?? ''),
            ),
            optionBuilder: (context, option, states) {
              _lit[option] = states;
              return SizedBox(
                key: ValueKey(option),
                width: 160,
                height: 40,
                child: Text(option),
              );
            },
          ),
        ),
      ),
    );
    await _press(tester, LogicalKeyboardKey.tab);
    await _press(tester, LogicalKeyboardKey.enter);
    expect(_litRow(), 'Option 2');
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Option 9', reason: 'eight show whole');
    _expectInView(tester, ['Option 2', 'Option 9']);
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(_litRow(), 'Option 2');
    await _press(tester, LogicalKeyboardKey.arrowDown);
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Option 11', reason: 'past the disabled one');
    _expectInView(tester, ['Option 11']);
    await _press(tester, LogicalKeyboardKey.end);
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Option 39');
    await _press(tester, LogicalKeyboardKey.home);
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(_litRow(), 'Option 0');
  }, variant: _desktops);

  testWidgets("a combobox's list goes a page on, by the rows that show", (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: RawCombobox<String>(
              options: [for (var i = 0; i < 40; i++) 'Option $i'],
              optionsMaxHeight: 310,
              fieldBuilder: (context, field) => plainField(
                controller: field.controller,
                focusNode: field.focusNode,
                onSubmitted: field.submit,
              ),
              optionBuilder: (context, option, states) {
                _lit[option] = states;
                return SizedBox(
                  key: ValueKey(option),
                  height: 30,
                  child: Text(option),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await _press(tester, LogicalKeyboardKey.arrowDown, control: true);
    await _press(tester, LogicalKeyboardKey.arrowUp, control: true);
    expect(_litRow(), 'Option 0');
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Option 9', reason: 'ten show whole');
    _expectInView(tester, ['Option 0', 'Option 9']);
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(_litRow(), 'Option 18');
    _expectInView(tester, ['Option 9', 'Option 18']);
    await _press(tester, LogicalKeyboardKey.pageUp);
    expect(_litRow(), 'Option 9');
  });

  testWidgets(
    "a command palette's list goes a page on, past what is disabled",
    (tester) async {
      await tester.pumpWidget(
        harness(
          RawCommandPalette(
            commands: [
              for (var i = 0; i < 40; i++)
                RawCommand(
                  label: 'Command $i',
                  group: i < 3 ? 'Recent' : 'All',
                  enabled: i != 12,
                  onPressed: () {},
                ),
            ],
            maxHeight: 300,
            fieldBuilder: (context, field) => plainField(
              controller: field.controller,
              focusNode: field.focusNode,
              onSubmitted: field.submit,
            ),
            groupBuilder: (context, group) =>
                SizedBox(height: 30, child: Text(group)),
            itemBuilder: (context, command, states) {
              _lit[command.label] = states;
              return SizedBox(
                key: ValueKey(command.label),
                height: 40,
                child: Text(command.label),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_litRow(), 'Command 0');
      await _press(tester, LogicalKeyboardKey.pageDown);
      expect(_litRow(), 'Command 5', reason: 'two headings and six commands');
      _expectInView(tester, ['Command 0', 'Command 5']);
      await _press(tester, LogicalKeyboardKey.pageDown);
      _expectInView(tester, ['Command 5', _litRow()!]);
      await _press(tester, LogicalKeyboardKey.pageUp);
      _expectInView(tester, [_litRow()!]);
      for (var i = 0; i < 12; i++) {
        await _press(tester, LogicalKeyboardKey.pageDown);
      }
      expect(_litRow(), 'Command 39');
      for (var i = 0; i < 12; i++) {
        await _press(tester, LogicalKeyboardKey.pageUp);
      }
      expect(_litRow(), 'Command 0');
    },
  );
}

Widget _box({double? width, required double height, required Widget child}) =>
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, height: height, child: child),
    );

const _desktops = TargetPlatformVariant({
  TargetPlatform.windows,
  TargetPlatform.macOS,
});

// The states each row was drawn with last.
final Map<String, Set<WidgetState>> _lit = {};

String? _litRow() {
  final lit = [
    for (final MapEntry(:key, :value) in _lit.entries)
      if (value.contains(WidgetState.focused) &&
          find.byKey(ValueKey(key)).evaluate().isNotEmpty)
        key,
  ];
  return lit.length == 1
      ? lit.single
      : lit.isEmpty
      ? null
      : '$lit';
}

void _expectInView(WidgetTester tester, List<String> rows) {
  for (final row in rows) {
    final at = find.byKey(ValueKey(row));
    final rect = tester.getRect(at);
    final view = tester.getRect(
      find.ancestor(of: at, matching: find.byType(Scrollable)).last,
    );
    expect(
      rect.top >= view.top - 0.5 && rect.bottom <= view.bottom + 0.5,
      isTrue,
      reason: '$row ($rect) shows whole in $view',
    );
  }
}

Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool control = false,
}) async {
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}
