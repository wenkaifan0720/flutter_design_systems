import 'dart:ui' show CheckedState;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

@immutable
class _Entry {
  const _Entry(
    this.id, {
    this.task = '',
    this.hours,
    this.paid,
    this.due,
    this.billed = false,
    this.code = 1,
  });

  final int id, code;
  final String task;
  final num? hours;
  final RawMoney? paid;
  final DateTime? due;
  final bool billed;

  _Entry withTask(String task) => _Entry(
    id,
    task: task,
    hours: hours,
    paid: paid,
    due: due,
    billed: billed,
    code: code,
  );
  _Entry withHours(num? hours) => hours != null && hours > 24
      ? throw const FormatException('Up to 24')
      : _Entry(
          id,
          task: task,
          hours: hours,
          paid: paid,
          due: due,
          billed: billed,
          code: code,
        );
  _Entry withPaid(RawMoney? paid) => _Entry(
    id,
    task: task,
    hours: hours,
    paid: paid,
    due: due,
    billed: billed,
    code: code,
  );
  _Entry withDue(DateTime? due) => _Entry(
    id,
    task: task,
    hours: hours,
    paid: paid,
    due: due,
    billed: billed,
    code: code,
  );
  _Entry withBilled(bool billed) => _Entry(
    id,
    task: task,
    hours: hours,
    paid: paid,
    due: due,
    billed: billed,
    code: code,
  );
  _Entry withCode(String code) => _Entry(
    id,
    task: task,
    hours: hours,
    paid: paid,
    due: due,
    billed: billed,
    code: int.parse(code),
  );

  @override
  String toString() =>
      '$task|${hours ?? ''}|${paid?.minorUnits ?? ''}|'
      '${due == null ? '' : '${due!.year}-${due!.month}-${due!.day}'}|'
      '${billed ? 'yes' : 'no'}|$code';
}

void main() {
  late RawDataGridController<_Entry> controller;
  late List<List<RawDataGridChange<_Entry>>> calls;
  late List<int>? leftOut;
  var undone = 0;
  late List<String?> errors;
  late FocusNode after, before, focus;
  late String? copied;
  // What an app does with a change.
  late void Function(List<RawDataGridChange<_Entry>> changes) keep;

  RawDataGridController<_Entry> grid(List<_Entry> rows) {
    final made = RawDataGridController<_Entry>(
      rows: rows,
      rowKey: (entry) => entry.id,
      filter: (entry, query) => entry.task.contains(query),
      columns: [
        RawDataGridColumn.number(
          id: 'id',
          label: 'Number',
          width: 80,
          pinned: RawDataGridPin.start,
          valueOf: (entry) => entry.id,
        ),
        RawDataGridColumn.text(
          id: 'task',
          label: 'Task',
          width: 100,
          valueOf: (entry) => entry.task,
          withValue: (entry, task) => entry.withTask(task),
        ),
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          width: 100,
          fractionDigits: 1,
          valueOf: (entry) => entry.hours,
          withValue: (entry, hours) => entry.withHours(hours),
        ),
        RawDataGridColumn.money(
          id: 'paid',
          label: 'Paid',
          width: 100,
          valueOf: (entry) => entry.paid,
          withValue: (entry, paid) => entry.withPaid(paid),
          currencyOf: (entry) => 'EUR',
        ),
        RawDataGridColumn.date(
          id: 'due',
          label: 'Due',
          width: 100,
          valueOf: (entry) => entry.due,
          withValue: (entry, due) => entry.withDue(due),
        ),
        RawDataGridColumn.yesNo(
          id: 'billed',
          label: 'Billed',
          width: 100,
          valueOf: (entry) => entry.billed,
          withValue: (entry, billed) => entry.withBilled(billed),
        ),
        RawDataGridColumn(
          id: 'code',
          label: 'Code',
          width: 100,
          textOf: (entry) => '${entry.code}',
          withValue: (entry, code) => entry.withCode(code),
        ),
      ],
    );
    addTearDown(made.dispose);
    return made;
  }

  setUp(() {
    controller = grid([
      const _Entry(1, task: 'Draw', hours: 1.25),
      const _Entry(2, task: 'Build', hours: 8),
      const _Entry(3, task: 'Test', hours: 3),
      for (var i = 4; i < 40; i++) _Entry(i, task: 'Task $i'),
    ]);
    calls = [];
    leftOut = [];
    errors = [];
    copied = null;
    focus = FocusNode();
    before = FocusNode();
    addTearDown(focus.dispose);
    after = FocusNode();
    addTearDown(before.dispose);
    addTearDown(after.dispose);
    keep = (changes) {
      final now = {
        for (final change in changes) change.before.id: change.after,
      };
      controller.rows = [
        for (final entry in controller.rows) now[entry.id] ?? entry,
      ];
    };
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          copied = (call.arguments as Map)['text'] as String?;
        case 'Clipboard.getData':
          return {'text': copied};
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  });

  Future<void> show(
    WidgetTester t, {
    bool canChange = true,
    Locale locale = const Locale('en'),
    TextDirection way = TextDirection.ltr,
    double width = 700,
    Widget Function(BuildContext context, RawDataGridCell<_Entry> cell)? cell,
  }) => t.pumpWidget(
    Localizations(
      locale: locale,
      delegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: way,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(800, 600),
            supportsAnnounce: true,
          ),
          child: TapRegionSurface(
            child: DefaultTextEditingShortcuts(
              child: Shortcuts(
                shortcuts: WidgetsApp.defaultShortcuts,
                child: Actions(
                  actions: {
                    ...WidgetsApp.defaultActions,
                    UndoTextIntent: CallbackAction<UndoTextIntent>(
                      onInvoke: (_) => undone++,
                    ),
                  },
                  child: FocusScope(
                    autofocus: true,
                    child: Overlay.wrap(
                      child: ColoredBox(
                        color: const Color(0xFFEEEEEE),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: width,
                              height: 200,
                              child: RawDataGrid<_Entry>(
                                controller: controller,
                                semanticLabel: 'Entries',
                                focusNode: focus,
                                rowExtent: 20,
                                headingBuilder: (context, heading) =>
                                    Text(heading.column.label, softWrap: false),
                                cellBuilder:
                                    cell ??
                                    (context, cell) =>
                                        Text(cell.text, softWrap: false),
                                handleBuilder: (context) =>
                                    const SizedBox.square(
                                      key: ValueKey('dot'),
                                      dimension: 8,
                                    ),
                                onRowsChanged: canChange
                                    ? (changes) {
                                        calls.add(changes);
                                        keep(changes);
                                      }
                                    : null,
                                onLeftOut: leftOut?.add,
                                editorBuilder: (context, editor) {
                                  errors.add(editor.errorText);
                                  return ColoredBox(
                                    key: const ValueKey('editor'),
                                    color: const Color(0xFFFFFFFF),
                                    child: editor.field,
                                  );
                                },
                              ),
                            ),
                            for (final node in [before, after])
                              Focus(
                                focusNode: node,
                                child: const SizedBox(width: 20, height: 20),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> key(
    WidgetTester t,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? and,
  }) async {
    if (and != null) await t.sendKeyDownEvent(and);
    await t.sendKeyEvent(key);
    if (and != null) await t.sendKeyUpEvent(and);
    await t.pump();
  }

  LogicalKeyboardKey command() => defaultTargetPlatform == TargetPlatform.macOS
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;
  const desktops = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
  });
  const phones = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  // What a browser or the system does with a letter.
  Future<void> type(WidgetTester t, String text) async {
    t.testTextInput.enterText(text);
    await t.pump();
  }

  Future<void> begin(WidgetTester t, int row, String column) async {
    controller.selectCell(row, column);
    focus.requestFocus();
    await t.pump();
  }

  String row(int i) => '${controller.rowAt(i)}';
  String where() =>
      '${controller.range.value!.row} ${controller.range.value!.column}';
  String field(WidgetTester t) =>
      t.widget<EditableText>(find.byType(EditableText)).controller.text;
  final editor = find.byKey(const ValueKey('editor'));

  group('typing', () {
    testWidgets('a letter writes over the cell, and Enter goes down', (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'task');
      expect(editor, findsNothing);
      await type(t, 'S');
      expect(editor, findsOneWidget);
      await type(t, 'Sketch');
      await key(t, LogicalKeyboardKey.enter);
      expect(editor, findsNothing);
      expect(row(0), startsWith('Sketch|1.25|'));
      expect(where(), '1 task');
      expect(calls.single.single.before.task, 'Draw');
      expect(calls.single.single.after.task, 'Sketch');
      // And on.
      await type(t, 'Saw');
      await key(t, LogicalKeyboardKey.enter, and: LogicalKeyboardKey.shiftLeft);
      expect(row(1), startsWith('Saw|'));
      expect(where(), '0 task');
      expect(field(t), '');
    }, variant: desktops);

    testWidgets('Enter, F2 and a double click open it with what is in it', (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'hours');
      await key(t, LogicalKeyboardKey.enter);
      expect(field(t), '1.25');
      await key(t, LogicalKeyboardKey.escape);
      expect(editor, findsNothing);
      await key(t, LogicalKeyboardKey.f2);
      expect(field(t), '1.25');
      // Nothing was changed, so nothing is said of it.
      await key(t, LogicalKeyboardKey.enter);
      expect(calls, isEmpty);

      for (var i = 0; i < 2; i++) {
        await t.tapAt(const Offset(90, 70), kind: PointerDeviceKind.mouse);
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(field(t), 'Test');
      await type(t, 'Tests');
      // A press outside puts it.
      await t.tapAt(const Offset(400, 400), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(row(2), startsWith('Tests|'));
      expect(editor, findsNothing);
    }, variant: desktops);

    testWidgets('Escape leaves the cell as it was', (t) async {
      await show(t);
      await begin(t, 0, 'task');
      await type(t, 'Sketch');
      await key(t, LogicalKeyboardKey.escape);
      expect(row(0), startsWith('Draw|'));
      expect(where(), '0 task');
      expect(calls, isEmpty);
      expect(field(t), '');
    }, variant: desktops);

    testWidgets('an arrow goes on after a letter, and stays in an opened one', (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'task');
      await type(t, 'Saw');
      await key(t, LogicalKeyboardKey.arrowRight);
      expect(row(0), startsWith('Saw|'));
      expect(where(), '0 hours');
      await key(t, LogicalKeyboardKey.f2);
      await key(t, LogicalKeyboardKey.arrowLeft);
      expect(where(), '0 hours');
      expect(editor, findsOneWidget);
    }, variant: desktops);

    testWidgets('Alt and Enter begin a line', (t) async {
      await show(t);
      await begin(t, 0, 'task');
      await type(t, 'one');
      final cell = t.getRect(editor);
      await key(t, LogicalKeyboardKey.enter, and: LogicalKeyboardKey.altLeft);
      expect(field(t), 'one\n');
      // It grows over the rows below.
      expect(t.getRect(editor).height, greaterThan(cell.height));
      expect(t.getRect(editor).topLeft, cell.topLeft);
      await type(t, 'one\ntwo');
      await key(t, LogicalKeyboardKey.enter);
      expect(row(0), startsWith('one\ntwo|'));
    }, variant: desktops);

    testWidgets('an input method has Enter first', (t) async {
      await show(t);
      await begin(t, 0, 'task');
      t.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'か',
          selection: TextSelection.collapsed(offset: 1),
          composing: TextRange(start: 0, end: 1),
        ),
      );
      await t.pump();
      expect(editor, findsOneWidget);
      await key(t, LogicalKeyboardKey.enter);
      expect(editor, findsOneWidget);
      await type(t, '課');
      // Safari writes the line, and no key comes.
      await type(t, '課\n');
      expect(row(0), startsWith('課|'));
      expect(where(), '1 task');
    }, variant: desktops);

    testWidgets('a cell or a grid that is only to read takes nothing', (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'id');
      await type(t, '7');
      await key(t, LogicalKeyboardKey.enter);
      expect(editor, findsNothing);
      expect(field(t), '');
      await show(t, canChange: false);
      controller.selectCell(0, 'task');
      for (final pressed in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.delete,
      ]) {
        await key(t, pressed);
      }
      controller
        ..edit()
        ..clear();
      await t.pump();
      expect(editor, findsNothing);
      expect(calls, isEmpty);
    }, variant: desktops);

    testWidgets("another cell's text doesn't come back with undo", (t) async {
      await show(t);
      await begin(t, 0, 'task');
      await type(t, 'Saw');
      await t.pump(const Duration(seconds: 1));
      await key(t, LogicalKeyboardKey.enter);
      await t.pump(const Duration(seconds: 1));
      await key(t, LogicalKeyboardKey.keyZ, and: command());
      expect(editor, findsNothing);
      expect(field(t), '');
      await key(t, LogicalKeyboardKey.f2);
      await type(t, 'Builds');
      await t.pump(const Duration(seconds: 1));
      for (var i = 0; i < 4; i++) {
        await key(t, LogicalKeyboardKey.keyZ, and: command());
      }
      expect(field(t), isNot('Saw'));
    }, variant: desktops);
  });

  testWidgets('who types faster than it is drawn loses nothing', (t) async {
    await show(t);
    await begin(t, 0, 'task');
    for (final text in ['Saw', 'Sand', 'Glue']) {
      // A browser adds to what its own field has.
      expect(t.testTextInput.editingState!['text'], '', reason: text);
      t.testTextInput.enterText(text);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
    }
    await t.pump();
    expect(
      [for (var i = 0; i < 3; i++) controller.rowAt(i)!.task],
      ['Saw', 'Sand', 'Glue'],
    );
  }, variant: desktops);

  testWidgets("undo is the field's in a cell that is edited, else the app's", (
    t,
  ) async {
    undone = 0;
    await show(t);
    await begin(t, 0, 'task');
    await key(t, LogicalKeyboardKey.keyZ, and: command());
    expect(undone, 1);
    await key(t, LogicalKeyboardKey.f2);
    final before = field(t);
    await t.pump(const Duration(seconds: 1));
    await type(t, 'Saw');
    await t.pump(const Duration(seconds: 1));
    await key(t, LogicalKeyboardKey.keyZ, and: command());
    expect(undone, 1);
    expect(field(t), before);
  }, variant: desktops);

  for (final wait in [Duration.zero, const Duration(seconds: 1)]) {
    testWidgets('undo goes back to what was in the cell, typed after $wait', (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'task');
      await key(t, LogicalKeyboardKey.f2);
      await t.pump(wait);
      await type(t, 'Draw!');
      await t.pump(const Duration(seconds: 1));
      await key(t, LogicalKeyboardKey.keyZ, and: command());
      expect(field(t), 'Draw');
      // What people emptied themselves comes back empty.
      await type(t, '');
      await t.pump(const Duration(seconds: 1));
      await type(t, 'Saw');
      await t.pump(const Duration(seconds: 1));
      await key(t, LogicalKeyboardKey.keyZ, and: command());
      expect(field(t), '');
    }, variant: desktops);
  }

  group('Tab', () {
    testWidgets('opens the next cell that can be changed', (t) async {
      await show(t);
      await begin(t, 0, 'task');
      await type(t, 'Saw');
      await key(t, LogicalKeyboardKey.tab);
      expect(where(), '0 hours');
      expect(field(t), '1.25');
      await type(t, '2');
      await key(t, LogicalKeyboardKey.tab);
      expect(where(), '0 paid');
      await type(t, '12.5');
      await key(t, LogicalKeyboardKey.tab);
      await type(t, '3/4/2026');
      await key(t, LogicalKeyboardKey.tab);
      // A yes or no isn't opened, and Tab still goes on from it.
      expect(where(), '0 billed');
      expect(editor, findsNothing);
      await key(t, LogicalKeyboardKey.space);
      await key(t, LogicalKeyboardKey.tab);
      expect(where(), '0 code');
      await type(t, '9');
      // Over the column that is only to read, to the next row.
      await key(t, LogicalKeyboardKey.tab);
      expect(row(0), 'Saw|2|1250|2026-3-4|yes|9');
      expect(where(), '1 task');
      expect(editor, findsOneWidget);
      await key(t, LogicalKeyboardKey.tab, and: LogicalKeyboardKey.shiftLeft);
      expect(where(), '0 code');
    }, variant: desktops);

    testWidgets('leaves the grid from the last one, and while nothing is '
        'edited', (t) async {
      await show(t);
      await begin(t, 38, 'code');
      await type(t, '5');
      await key(t, LogicalKeyboardKey.tab);
      expect(row(38), endsWith('|5'));
      expect(before.hasFocus, isTrue);
      await begin(t, 0, 'task');
      await key(t, LogicalKeyboardKey.tab);
      expect(before.hasFocus, isTrue);
    }, variant: desktops);
  });

  group('a value', () {
    testWidgets('is read in the language of the app', (t) async {
      await show(t, locale: const Locale('de'));
      await begin(t, 0, 'paid');
      await type(t, '1.234,50');
      await key(t, LogicalKeyboardKey.tab);
      await type(t, '4.3.26');
      await key(t, LogicalKeyboardKey.enter);
      expect(row(0), 'Draw|1.25|123450|2026-3-4|no|1');
      controller
        ..selectCell(0, 'hours')
        ..edit();
      await t.pump();
      expect(field(t), '1,25');
    }, variant: desktops);

    testWidgets("that can't be there keeps the editor open, and says why", (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'hours');
      await type(t, 'many');
      await key(t, LogicalKeyboardKey.enter);
      expect(errors.last, "Can't read this number");
      expect(where(), '0 hours');
      // Nor does a press leave it.
      await t.tapAt(const Offset(90, 70), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(where(), '0 hours');
      expect(field(t), 'many');
      await type(t, '25');
      expect(errors.last, isNull);
      await key(t, LogicalKeyboardKey.tab);
      expect(errors.last, 'Up to 24');
      expect(calls, isEmpty);
      await type(t, '24');
      await key(t, LogicalKeyboardKey.tab);
      expect(row(0), startsWith('Draw|24|'));
    }, variant: desktops);

    testWidgets('goes into all selected cells with Command and Enter', (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'task');
      controller
        ..selectCell(0, 'id')
        ..selectCell(2, 'task', extend: true);
      await t.pump();
      // The keyboard is in a column to read: one cell on.
      controller
        ..selectCell(0, 'task')
        ..selectCell(2, 'task', extend: true);
      await type(t, 'Saw');
      await key(t, LogicalKeyboardKey.enter, and: command());
      expect(
        [for (var i = 0; i < 4; i++) controller.rowAt(i)!.task],
        ['Saw', 'Saw', 'Saw', 'Task 4'],
      );
      expect(calls.single, hasLength(3));
      expect(controller.range.value!.cellCount, 3);
    }, variant: desktops);

    testWidgets('yes or no: Space turns it over, in all that are selected', (
      t,
    ) async {
      controller.rows = const [_Entry(1), _Entry(2, billed: true), _Entry(3)];
      await show(t);
      await begin(t, 0, 'billed');
      controller.selectCell(2, 'billed', extend: true);
      await key(t, LogicalKeyboardKey.space);
      expect(
        [for (final entry in controller.rows) entry.billed],
        [true, true, true],
      );
      // Only those that it changed.
      expect([for (final change in calls.single) change.after.id], [1, 3]);
      await type(t, 'x');
      expect(editor, findsNothing);
      await key(t, LogicalKeyboardKey.enter);
      expect(controller.rows.first.billed, isFalse);
    }, variant: desktops);

    testWidgets('a check box in a cell changes it', (t) async {
      await show(
        t,
        cell: (context, cell) => cell.value is bool
            ? GestureDetector(
                onTap: () => cell.onChanged!(!(cell.value! as bool)),
                child: const Text('box'),
              )
            : Text('${cell.text} ${cell.onChanged == null}'),
      );
      await begin(t, 1, 'task');
      await key(t, LogicalKeyboardKey.f2);
      await type(t, 'Saw');
      // Before a frame has shown what was typed.
      final box = find.text('box').at(1);
      final onTap = t
          .widget<GestureDetector>(
            find
                .ancestor(of: box, matching: find.byType(GestureDetector))
                .first,
          )
          .onTap!;
      onTap();
      await t.pump();
      expect(row(1), startsWith('Saw|'));
      expect(row(1), contains('|yes|'));
      expect(where(), '1 billed');
      expect(editor, findsNothing);
      expect(find.text('1 true'), findsOneWidget);
      expect(find.text('Draw false'), findsOneWidget);
    });
  });

  testWidgets('a yes or no that can be changed is one checkbox for a screen '
      'reader', (t) async {
    final semantics = t.ensureSemantics();
    await show(
      t,
      cell: (context, cell) => cell.onChanged != null && cell.value is bool
          ? RawButton(
              role: RawButtonRole.checkbox,
              checked: cell.value! as bool,
              semanticLabel: cell.column.label,
              onPressed: () => cell.onChanged!(!(cell.value! as bool)),
              builder: (context, states, _) =>
                  const SizedBox.square(key: ValueKey('box'), dimension: 16),
            )
          : Text(cell.text, softWrap: false),
    );
    SemanticsNode node() =>
        t.getSemantics(find.byKey(const ValueKey('box')).first);
    expect(
      node(),
      isSemantics(
        label: 'Billed',
        hasCheckedState: true,
        isChecked: false,
        hasTapAction: true,
        customActions: const [
          CustomSemanticsAction(label: 'Copy'),
          CustomSemanticsAction(label: 'Paste'),
        ],
      ),
    );
    // As large as the cell, and nothing else is in there.
    expect(node().rect.size, const Size(100, 20));
    t.semantics.tap(find.semantics.byPredicate((other) => other == node()));
    await t.pump();
    expect(calls.single.single.after.billed, isTrue);
    expect(controller.range.value?.column, 'billed');
    expect(
      node().getSemanticsData().flagsCollection.isChecked,
      CheckedState.isTrue,
    );
    semantics.dispose();
  });

  group('emptying', () {
    testWidgets('Delete empties what can be empty', (t) async {
      await show(t);
      await begin(t, 0, 'id');
      controller.selectCell(1, 'code', extend: true);
      await key(t, LogicalKeyboardKey.delete);
      expect([row(0), row(1)], ['||||no|1', '||||no|1']);
      expect(calls.single, hasLength(2));
      // The code has to be a number.
      expect(leftOut, [2]);
    }, variant: desktops);

    testWidgets('cutting copies it first', (t) async {
      await show(t);
      await begin(t, 0, 'task');
      controller.selectCell(0, 'hours', extend: true);
      await key(t, LogicalKeyboardKey.keyX, and: command());
      await t.pump();
      expect(copied, 'Draw\t1.25');
      expect(row(0), '||||no|1');
    }, variant: desktops);
  });

  group('pasting', () {
    // The same three cells, as each of them puts them there.
    const sources = {
      'Excel': 'Saw\t1.5\t€1,250.00\r\n"two\nlines"\t2\t3\r\n',
      'Numbers': 'Saw\t1.5\t€1,250.00\n"two\nlines"\t2\t3',
      'Google Sheets': 'Saw\t1.5\t€1,250.00\n"two\nlines"\t2\t3',
    };
    for (final MapEntry(key: source, value: text) in sources.entries) {
      testWidgets('from $source', (t) async {
        await show(t);
        await begin(t, 1, 'task');
        copied = text;
        await key(t, LogicalKeyboardKey.keyV, and: command());
        await t.pump();
        expect(
          [for (var i = 0; i < 4; i++) row(i)],
          [
            'Draw|1.25|||no|1',
            'Saw|1.5|125000||no|1',
            'two\nlines|2|300||no|1',
            'Task 4||||no|1',
          ],
        );
        expect(calls.single, hasLength(2));
        expect(leftOut, isEmpty);
        final range = controller.range.value!;
        expect((range.row, range.firstRow, range.lastRow), (1, 1, 2));
        expect(range.columns, ['task', 'hours', 'paid']);
      }, variant: desktops);
    }

    testWidgets('a browser writes it into the field', (t) async {
      await show(t);
      await begin(t, 0, 'task');
      await type(t, 'Saw\t2\nPaint\t3');
      expect(editor, findsNothing);
      expect(field(t), '');
      expect([row(0), row(1)], [startsWith('Saw|2|'), startsWith('Paint|3|')]);
    }, variant: desktops);

    testWidgets('one value goes into all selected cells that take it', (
      t,
    ) async {
      await show(t);
      await begin(t, 0, 'id');
      controller.selectCell(1, 'hours', extend: true);
      copied = '7';
      await controller.paste();
      await t.pump();
      expect([row(0), row(1)], ['7|7|||no|1', '7|7|||no|1']);
      expect([controller.rowAt(0)!.id, controller.rowAt(1)!.id], [1, 2]);
      expect(leftOut, isEmpty);
    });

    testWidgets("what doesn't fit is left out, and counted", (t) async {
      await show(t);
      await begin(t, 37, 'billed');
      // Wrong: maybe, x, 30 in the code is fine; the third row is beyond the
      // last one, and so is the third column.
      copied = 'yes\t30\tmore\nmaybe\tx\t\nno\t4';
      await controller.paste();
      await t.pump();
      expect(row(37), endsWith('|yes|30'));
      expect(row(38), endsWith('|no|1'));
      expect(leftOut, [5]);
      expect(controller.range.value!.cellCount, 4);
    });

    testWidgets('dates and amounts as the app itself copies them', (t) async {
      controller.rows = [
        _Entry(
          1,
          task: 'a\t"b"',
          hours: 1234.5678,
          paid: const RawMoney(-123456, 'EUR'),
          due: DateTime(2026, 11, 26),
          billed: true,
          code: 7,
        ),
        const _Entry(2),
      ];
      // Over 24 hours are wrong here, so without them.
      await show(t, locale: const Locale('de'));
      await begin(t, 0, 'paid');
      controller.selectCell(0, 'code', extend: true);
      await controller.copy();
      controller.selectCell(1, 'paid');
      await controller.paste();
      await t.pump();
      expect(row(1), '||-123456|2026-11-26|yes|7');
      controller
        ..selectCell(0, 'task')
        ..selectCell(0, 'hours', extend: true);
      await controller.copy();
      expect(copied, '"a\t""b"""\t1.234,5678');
    });
  });

  group('a row that was changed', () {
    List<int> ids() => [for (var i = 0; i < 4; i++) controller.rowAt(i)!.id];

    testWidgets('goes to its place once the keyboard leaves it', (t) async {
      controller.sortBy('hours');
      await show(t);
      expect(ids(), [1, 3, 2, 4]);
      await begin(t, 0, 'hours');
      await type(t, '9');
      await key(t, LogicalKeyboardKey.tab);
      expect(ids(), [1, 3, 2, 4]);
      await key(t, LogicalKeyboardKey.escape);
      await key(t, LogicalKeyboardKey.arrowLeft);
      expect(ids(), [1, 3, 2, 4]);
      await key(t, LogicalKeyboardKey.arrowDown);
      // With the keyboard in the row that was the second one.
      expect(ids(), [3, 2, 1, 4]);
      expect(where(), '0 hours');
    }, variant: desktops);

    testWidgets('stays too when it is filtered out', (t) async {
      controller.query = 'T';
      await show(t);
      expect(controller.rowAt(0)!.id, 3);
      await begin(t, 0, 'task');
      await type(t, 'Saw');
      await key(t, LogicalKeyboardKey.tab);
      expect(controller.rowAt(0)!.id, 3);
      expect(row(0), startsWith('Saw|'));
      await key(t, LogicalKeyboardKey.enter);
      expect(controller.rowAt(0)!.id, 4);
      expect(where(), '0 hours');
    }, variant: desktops);

    testWidgets('a mouse that presses another one draws nothing for it', (
      t,
    ) async {
      controller.sortBy('hours');
      await show(t);
      await begin(t, 0, 'hours');
      await type(t, '9');
      await key(t, LogicalKeyboardKey.tab);
      // The row with the 8.
      final mouse = await t.startGesture(
        const Offset(90, 70),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
      expect(where(), '2 task');
      await mouse.up();
      await t.pump();
      expect(controller.range.value!.cellCount, 1);
      expect(controller.rowAt(controller.range.value!.row)!.id, 2);
    }, variant: desktops);

    testWidgets('moves with its editor when other rows come, and closes it '
        'when it is taken away', (t) async {
      await show(t);
      await begin(t, 1, 'task');
      await type(t, 'Saw');
      controller.rows = [const _Entry(99), ...controller.rows];
      await t.pump();
      expect(where(), '2 task');
      expect(field(t), 'Saw');
      expect(t.getTopLeft(editor).dy, 60);
      await key(t, LogicalKeyboardKey.enter);
      expect(row(2), startsWith('Saw|'));
      await type(t, 'x');
      controller.rows = [
        for (final entry in controller.rows)
          if (entry.id != 3) entry,
      ];
      await t.pump();
      expect(editor, findsNothing);
      expect(field(t), '');
      expect(calls, hasLength(1));
    }, variant: desktops);
  });

  testWidgets('the editor goes with its cell, under the headings and the '
      'pinned columns', (t) async {
    await show(t, width: 400);
    await begin(t, 0, 'task');
    await key(t, LogicalKeyboardKey.enter);
    expect(t.getRect(editor), const Rect.fromLTWH(80, 20, 100, 20));
    final mouse = TestPointer(7, PointerDeviceKind.mouse);
    await t.sendEventToBinding(mouse.hover(const Offset(300, 100)));
    await t.sendEventToBinding(mouse.scroll(const Offset(50, 0)));
    await t.pump();
    expect(t.getRect(editor).left, 30);
    expect(editor.hitTestable(at: const Alignment(.5, 0)), findsOneWidget);
    expect(editor.hitTestable(at: Alignment.centerLeft), findsNothing);
  }, variant: desktops);

  testWidgets('from right to left', (t) async {
    await show(t, way: TextDirection.rtl, locale: const Locale('ar'));
    await begin(t, 0, 'task');
    await type(t, 'ا');
    expect(t.getRect(editor), const Rect.fromLTWH(620, 20, 100, 20));
    await key(t, LogicalKeyboardKey.arrowLeft);
    expect(where(), '0 hours');
    await key(t, LogicalKeyboardKey.enter);
    expect(field(t), '١٫٢٥');
    await type(t, '٣٫٥');
    await key(t, LogicalKeyboardKey.enter);
    expect(row(0), startsWith('ا|3.5|'));
  }, variant: desktops);

  group('a finger', () {
    testWidgets('opens the cell with a second tap', (t) async {
      await show(t);
      await t.tapAt(const Offset(190, 30));
      await t.pump();
      expect(where(), '0 hours');
      expect(editor, findsNothing);
      expect(t.testTextInput.isVisible, isFalse);
      expect(find.byKey(const ValueKey('dot')), findsNWidgets(2));
      await t.pump(const Duration(seconds: 1));
      await t.tapAt(const Offset(190, 30));
      await t.pump();
      await t.pump();
      expect(field(t), '1.25');
      expect(t.testTextInput.isVisible, isTrue);
      expect(find.byKey(const ValueKey('dot')), findsNothing);
      expect(
        t.testTextInput.setClientArgs!['inputType'],
        containsPair('name', 'TextInputType.number'),
      );
      await type(t, '2.5');
      // A finger that scrolls leaves it open.
      await t.dragFrom(const Offset(90, 150), const Offset(0, -50));
      await t.pumpAndSettle();
      expect(editor, findsOneWidget);
      await t.tapAt(const Offset(300, 150));
      await t.pump();
      expect(row(0), startsWith('Draw|2.5|'));
      expect(editor, findsNothing);
      await t.pump(const Duration(seconds: 1));
      expect(t.testTextInput.isVisible, isFalse);
    }, variant: phones);

    testWidgets('the key for a line, or the one for done, is Enter', (t) async {
      await show(t);
      for (final x in [90.0, 90.0]) {
        await t.tapAt(Offset(x, 30));
        await t.pump(const Duration(seconds: 1));
      }
      await type(t, 'Saw');
      await type(t, 'Saw\n');
      expect(row(0), startsWith('Saw|'));
      expect(where(), '1 task');
      for (final x in [190.0, 190.0]) {
        await t.tapAt(Offset(x, 30));
        await t.pump(const Duration(seconds: 1));
      }
      await type(t, '2');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(row(0), startsWith('Saw|2|'));
      expect(where(), '1 hours');
    }, variant: phones);
  });

  testWidgets('a screen reader edits, pastes and hears what is wrong', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    leftOut = null;
    await show(t);
    await begin(t, 0, 'hours');
    await t.pump(const Duration(seconds: 1));
    t.takeAnnouncements();
    final cell = t.getSemantics(find.text('1.3'));
    int action(String label) => CustomSemanticsAction.getIdentifier(
      CustomSemanticsAction(label: label),
    );
    void act(String label) => t.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        nodeId: cell.id,
        viewId: t.view.viewId,
        arguments: action(label),
      ),
    );
    act('Edit');
    await t.pump();
    expect(field(t), '1.25');
    expect(find.semantics.byLabel('Hours'), findsWidgets);
    await type(t, 'many');
    await key(t, LogicalKeyboardKey.enter);
    expect(
      [for (final said in t.takeAnnouncements()) said.message],
      ["Can't read this number"],
    );
    await type(t, '3');
    await key(t, LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 200));
    expect(
      [for (final said in t.takeAnnouncements()) said.message],
      ['2, Hours, 8.0, 2 of 39'],
    );
    copied = 'x\ty';
    act('Paste');
    await t.pump();
    await t.pump();
    expect([
      for (final said in t.takeAnnouncements()) said.message,
    ], contains("2 values didn't fit"));
    await t.pump(const Duration(seconds: 1));
    semantics.dispose();
  }, variant: desktops);
}
