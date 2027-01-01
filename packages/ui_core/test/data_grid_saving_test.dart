import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

@immutable
class _Entry {
  const _Entry(this.id, {this.hours = 1, this.task = 'Draw', this.cost = 10});

  final int id;
  final num? hours;
  final String task;

  // Only the server knows it.
  final int cost;

  _Entry copyWith({num? Function()? hours, String? task}) => _Entry(
    id,
    hours: hours == null ? this.hours : hours(),
    task: task ?? this.task,
    cost: cost,
  );

  @override
  String toString() => '$id: $hours $task $cost';
}

// An answer that is given is there in the next frame.
const _soon = Duration(milliseconds: 1);

typedef _Changes = List<RawDataGridChange<_Entry>>;

void main() {
  // What the server has, and the requests and changes that wait for an answer.
  late List<_Entry> server;
  late List<(RawDataGridRequest<_Entry>, Completer<void>)> loads;
  late List<(_Changes, Completer<RawDataGridSaved<_Entry>>)> saves;
  late bool isSlow;
  late RawDataGridController<_Entry> controller;
  late List<RawDataGridRefusal<_Entry>> refusals;
  late List<_Changes> changed;

  setUp(() {
    server = [for (var i = 0; i < 300; i++) _Entry(i)];
    loads = [];
    saves = [];
    isSlow = false;
    refusals = [];
    changed = [];
    controller = RawDataGridController.lazy(
      rowKey: (entry) => entry.id,
      load: (request) async {
        // As it is while the server reads it.
        final rows = server
            .where((entry) => entry.task.contains(request.query))
            .toList();
        if (isSlow) {
          final answer = Completer<void>();
          loads.add((request, answer));
          await answer.future;
        }
        return RawDataGridResponse(
          rows: rows.skip(request.first).take(request.count).toList(),
          rowCount: rows.length,
        );
      },
      save: (changes) {
        saves.add((changes, Completer()));
        return saves.last.$2.future;
      },
      columns: [
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          width: 100,
          valueOf: (entry) => entry.hours,
          withValue: (entry, hours) => entry.copyWith(hours: () => hours),
        ),
        RawDataGridColumn.text(
          id: 'task',
          label: 'Task',
          width: 100,
          valueOf: (entry) => entry.task,
          withValue: (entry, task) => entry.copyWith(task: task),
        ),
        RawDataGridColumn.number(
          id: 'cost',
          label: 'Cost',
          width: 100,
          valueOf: (entry) => entry.cost,
        ),
      ],
    );
    addTearDown(controller.dispose);
  });

  Future<void> show(WidgetTester t, {bool tells = true}) async {
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay.wrap(
          child: Center(
            child: SizedBox(
              width: 400,
              height: 330,
              child: RawDataGrid<_Entry>(
                controller: controller,
                semanticLabel: 'Entries',
                rowExtent: 30,
                onRowsChanged: changed.add,
                onRefused: tells ? refusals.addAll : null,
                headingBuilder: (context, heading) =>
                    Text(heading.column.label),
                cellBuilder: (context, cell) => Text(
                  [
                    '${cell.index} ${cell.column.id} ${cell.text}',
                    if (cell.errorText case final error?) '($error)',
                    if (cell.states.contains(WidgetState.error)) '!',
                  ].join(' '),
                ),
                editorBuilder: (context, editor) => Column(
                  children: [
                    editor.field,
                    if (editor.errorText case final error?)
                      Text('at it: $error'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump(_soon);
    await t.pump(_soon);
  }

  Future<void> type(WidgetTester t, int row, String column, String text) async {
    controller
      ..selectCell(row, column)
      ..edit();
    await t.pump();
    await t.pump();
    t.testTextInput.enterText(text);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
  }

  Future<void> answer(
    WidgetTester t,
    int i, {
    List<_Entry> rows = const [],
    Map<Object, String> refused = const {},
  }) async {
    saves[i].$2.complete(RawDataGridSaved(rows: rows, refused: refused));
    await t.pump(_soon);
  }

  List<String> sent(int i) => [
    for (final change in saves[i].$1) '${change.before} > ${change.after}',
  ];

  testWidgets('a change is shown at once, and then as the server has it', (
    t,
  ) async {
    await show(t);
    await type(t, 2, 'hours', '5');
    expect(find.text('2 hours 5'), findsOneWidget);
    expect(sent(0), ['2: 1 Draw 10 > 2: 5 Draw 10']);
    expect(controller.rows[2].hours, 5);
    await answer(t, 0, rows: [const _Entry(2, hours: 5, cost: 50)]);
    expect(find.text('2 hours 5'), findsOneWidget);
    expect(find.text('2 cost 50'), findsOneWidget);
    // And without the row, as people typed it.
    await type(t, 3, 'task', 'Build');
    await answer(t, 1);
    expect(find.text('3 task Build'), findsOneWidget);
    expect(changed, hasLength(2));
  });

  testWidgets(
    'a second change of a row waits, and goes on from what the server '
    'made of the first',
    (t) async {
      await show(t);
      await type(t, 2, 'hours', '5');
      await type(t, 2, 'task', 'Build');
      await type(t, 2, 'task', 'Paint');
      await type(t, 3, 'task', 'Build');
      // Only another row doesn't wait.
      expect(saves, hasLength(2));
      expect(sent(1), ['3: 1 Draw 10 > 3: 1 Build 10']);
      expect(find.text('2 task Paint'), findsOneWidget);
      await answer(t, 0, rows: [const _Entry(2, hours: 4.5, cost: 45)]);
      expect(sent(2), ['2: 4.5 Draw 45 > 2: 4.5 Paint 45']);
      expect(find.text('2 hours 4.5'), findsOneWidget);
      expect(find.text('2 task Paint'), findsOneWidget);
      await answer(t, 2);
      expect(find.text('2 task Paint'), findsOneWidget);
      expect(saves, hasLength(3));
    },
  );

  testWidgets(
    'a refused change comes back with the reason, and Enter opens what '
    'was typed',
    (t) async {
      await show(t);
      await type(t, 2, 'hours', '30');
      await answer(t, 0, refused: {2: 'At most 24'});
      expect(find.text('2 hours 1 (At most 24) !'), findsOneWidget);
      expect(find.text('2 task Draw'), findsOneWidget);
      final refusal = refusals.single;
      expect(refusal.errorText, 'At most 24');
      expect(refusal.error, isNull);
      expect('${refusal.change.after}', '2: 30 Draw 10');

      controller.selectCell(2, 'hours');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(
        t.widget<EditableText>(find.byType(EditableText)).controller.text,
        '30',
      );
      expect(find.text('at it: At most 24'), findsOneWidget);
      t.testTextInput.enterText('3');
      await t.pump();
      expect(find.text('at it: At most 24'), findsNothing);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(sent(1), ['2: 1 Draw 10 > 2: 3 Draw 10']);
      expect(find.text('2 hours 3'), findsOneWidget);
      await answer(t, 1);
      expect(find.textContaining('!'), findsNothing);
    },
  );

  testWidgets('a mark goes once people have seen to it', (t) async {
    await show(t);
    // The messages about them that can go.
    var settled = 0;
    Future<void> refuse() async {
      await type(t, 2, 'task', 'Nap');
      await answer(t, saves.length - 1, refused: {2: 'No'});
      expect(find.text('2 task Draw (No) !'), findsOneWidget);
      unawaited(refusals.last.settled.then((_) => settled++));
      await t.pump(_soon);
      expect(settled, refusals.length - 1);
      controller.selectCell(2, 'task');
      await t.pump();
    }

    // They leave it as it was.
    await refuse();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    expect(find.text('2 task Draw'), findsOneWidget);
    // They type what it was.
    await refuse();
    await type(t, 2, 'task', 'Draw');
    expect(find.text('2 task Draw'), findsOneWidget);
    expect(settled, 2);
    // They empty it.
    await refuse();
    await t.sendKeyEvent(LogicalKeyboardKey.delete);
    await t.pump();
    expect(find.text('2 task '), findsOneWidget);
    expect(saves, hasLength(4));
    await answer(t, 3);
    // Another cell of the row has nothing to do with it.
    server[2] = const _Entry(2);
    controller.update([const _Entry(2)]);
    await t.pump();
    await refuse();
    await type(t, 2, 'hours', '2');
    expect(find.text('2 task Draw (No) !'), findsOneWidget);
    await answer(t, 5);
    expect(find.text('2 task Draw (No) !'), findsOneWidget);
    expect(settled, 3);
  });

  testWidgets('of many only the refused ones come back', (t) async {
    await show(t);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => call.method == 'Clipboard.getData'
              ? {'text': '7\n8\n9\n10'}
              : null,
        );
    controller.selectCell(0, 'hours');
    unawaited(controller.paste());
    await t.pump(_soon);
    expect(saves.single.$1, hasLength(4));
    await answer(t, 0, refused: {1: 'Locked', 3: 'Locked'});
    expect(find.text('0 hours 7'), findsOneWidget);
    expect(find.text('1 hours 1 (Locked) !'), findsOneWidget);
    expect(find.text('2 hours 9'), findsOneWidget);
    expect(find.text('3 hours 1 (Locked) !'), findsOneWidget);
    expect(refusals, hasLength(2));
  });

  testWidgets('without a connection all come back, and can be saved again', (
    t,
  ) async {
    await show(t);
    await type(t, 2, 'hours', '5');
    saves[0].$2.completeError(Exception('offline'));
    await t.pump(_soon);
    expect(t.takeException(), isNull);
    expect(find.text('2 hours 1 (Not saved) !'), findsOneWidget);
    expect(refusals.single.error, isException);
    await type(t, 3, 'hours', '30');
    await answer(t, 1, refused: {3: 'At most 24'});
    // Typed by now, and saved.
    await type(t, 2, 'task', 'Build');
    await answer(t, 2);
    controller.retry();
    await t.pump();
    // What the server refused isn't asked again.
    expect(sent(3), ['2: 1 Build 10 > 2: 5 Build 10']);
    expect(find.text('2 hours 5'), findsOneWidget);
    await answer(t, 3);
    expect(find.text('2 hours 5'), findsOneWidget);
    expect(find.text('3 hours 1 (At most 24) !'), findsOneWidget);
    controller.retry();
    expect(saves, hasLength(4));
  });

  testWidgets('a fault in the code of the app is reported', (t) async {
    await show(t);
    await type(t, 2, 'hours', '5');
    saves[0].$2.completeError(StateError('a fault'));
    await t.pump(_soon);
    expect(t.takeException(), isStateError);
    expect(find.text('2 hours 1 (Not saved) !'), findsOneWidget);
  });

  testWidgets('a change finds its row after a search, and a refusal tells the '
      'app', (t) async {
    server[250] = const _Entry(250, task: 'Paint');
    await show(t);
    await type(t, 2, 'hours', '30');
    await type(t, 3, 'hours', '4');
    controller.query = 'Paint';
    await t.pump(const Duration(milliseconds: 250));
    await t.pump(_soon);
    expect(find.text('0 task Paint'), findsOneWidget);
    expect(controller.rowCount, 1);
    await answer(t, 0, refused: {2: 'At most 24'});
    await answer(t, 1);
    expect(find.text('0 hours 1'), findsOneWidget);
    expect(refusals.single.edit, isNull);
    expect(refusals.single.change.before.id, 2);
    server[3] = const _Entry(3, hours: 4);
    controller.query = '';
    await t.pump(const Duration(milliseconds: 250));
    await t.pump(_soon);
    expect(find.text('2 hours 1 (At most 24) !'), findsOneWidget);
    expect(find.text('3 hours 4'), findsOneWidget);
  });

  testWidgets('a button goes to what was refused', (t) async {
    await show(t);
    await type(t, 2, 'hours', '30');
    controller.selectCell(200, 'task');
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await answer(t, 0, refused: {2: 'At most 24'});
    refusals.single.edit!();
    await t.pump();
    await t.pump();
    expect(controller.range.value!.row, 2);
    expect(find.text('at it: At most 24'), findsOneWidget);
    expect(
      t.widget<EditableText>(find.byType(EditableText)).controller.text,
      '30',
    );
  });

  testWidgets('a screen reader hears why, where the app says nothing', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await show(t, tells: false);
    await type(t, 2, 'hours', '30');
    await t.pump(const Duration(milliseconds: 200));
    t.takeAnnouncements();
    await answer(t, 0, refused: {2: 'At most 24'});
    expect(t.takeAnnouncements().map((said) => said.message), ['At most 24']);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump(const Duration(milliseconds: 200));
    expect(
      t.takeAnnouncements().map((said) => said.message).join(),
      contains('1, At most 24'),
    );
    expect(find.semantics.byHint('At most 24'), findsOne);
    semantics.dispose();
  });

  testWidgets('a tooltip in the cell says why while people are there', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay.wrap(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 400,
              height: 330,
              child: RawDataGrid<_Entry>(
                controller: controller,
                rowExtent: 30,
                headingBuilder: (context, heading) => const SizedBox(),
                cellBuilder: (context, cell) => switch (cell.errorText) {
                  null => Text(cell.text),
                  final error => RawTooltipSemantics(
                    child: RawTooltipPlacement(
                      placement: const RawPopoverPlacement(
                        preferredExtent: 20,
                        matchAnchorWidth: false,
                      ),
                      builder: (context, positionDelegate) => RawTooltip(
                        semanticsTooltip: error,
                        positionDelegate: positionDelegate,
                        tooltipBuilder: (context, _) => Text('tip: $error'),
                        child: RawTooltipFocusTrigger(
                          child: SizedBox.expand(child: Text(cell.text)),
                        ),
                      ),
                    ),
                  ),
                },
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump(_soon);
    await type(t, 2, 'hours', '30');
    await answer(t, 0, refused: {2: 'At most 24'});
    await t.pump(const Duration(seconds: 1));
    final tip = find.text('tip: At most 24');
    // Enter has gone to the next row.
    expect(tip, findsNothing);
    expect(
      find.semantics.byHint('At most 24').evaluate().single,
      isSemantics(
        label: '1',
        hint: 'At most 24',
        tooltip: '',
        hasTapAction: true,
      ),
    );
    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    await key(LogicalKeyboardKey.arrowUp);
    expect(tip, findsOneWidget);
    // Most people go down, so it stands above.
    expect(t.getRect(tip).bottom, lessThanOrEqualTo(90));
    await key(LogicalKeyboardKey.arrowRight);
    expect(tip, findsNothing);
    await t.tapAt(const Offset(50, 105));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(controller.range.value!.row, 2);
    expect(tip, findsOneWidget);
    // The editor says it itself.
    await key(LogicalKeyboardKey.enter);
    expect(tip, findsNothing);
    await key(LogicalKeyboardKey.escape);
    await key(LogicalKeyboardKey.arrowDown);
    await key(LogicalKeyboardKey.arrowUp);
    expect(tip, findsNothing);
    semantics.dispose();
  });

  testWidgets('what somebody else changed comes in by its key, and leaves what '
      'people type', (t) async {
    await show(t);
    await type(t, 2, 'hours', '5');
    controller.update([
      const _Entry(2, hours: 8, task: 'Paint', cost: 80),
      const _Entry(4, task: 'Build'),
      // Not loaded.
      const _Entry(299, task: 'Build'),
    ]);
    await t.pump();
    expect(find.text('2 hours 5'), findsOneWidget);
    expect(find.text('2 task Paint'), findsOneWidget);
    expect(find.text('2 cost 80'), findsOneWidget);
    expect(find.text('4 task Build'), findsOneWidget);
    await answer(t, 0, refused: {2: 'No'});
    expect(find.text('2 hours 8 (No) !'), findsOneWidget);

    controller.selectCell(6, 'task');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    t.testTextInput.enterText('Mine');
    await t.pump();
    controller.update([const _Entry(6, hours: 3, task: 'Theirs')]);
    await t.pump();
    expect(find.text('Mine'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(sent(1), ['6: 3 Theirs 10 > 6: 3 Mine 10']);
  });

  testWidgets('an older answer does not bring back what was before', (t) async {
    await show(t);
    isSlow = true;
    controller.reload();
    await t.pump(_soon);
    expect(loads, isNotEmpty);
    await type(t, 2, 'hours', '5');
    await answer(t, 0);
    for (final (_, answer) in loads) {
      answer.complete();
    }
    await t.pump(_soon);
    await t.pump(_soon);
    expect(find.text('2 hours 5'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('what people undo is saved too', (t) async {
    await show(t);
    await type(t, 2, 'hours', '5');
    await answer(t, 0, rows: [const _Entry(2, hours: 5, cost: 50)]);
    final change = changed.single.single;
    controller.change([
      RawDataGridChange(before: change.after, after: change.before),
    ]);
    await t.pump();
    expect(find.text('2 hours 1'), findsOneWidget);
    expect(sent(1), ['2: 5 Draw 50 > 2: 1 Draw 50']);
    expect(changed, hasLength(1));
    await answer(t, 1);
    // There is nothing to undo a second time.
    controller.change([
      RawDataGridChange(before: change.after, after: change.before),
    ]);
    expect(saves, hasLength(2));
    // Nor of what was refused.
    await type(t, 3, 'hours', '30');
    await answer(t, 2, refused: {3: 'No'});
    final refused = changed.last.single;
    controller.change([
      RawDataGridChange(before: refused.after, after: refused.before),
    ]);
    expect(saves, hasLength(3));
  });

  testWidgets('a row that somebody added is seen, and asked for once', (
    t,
  ) async {
    await show(t);
    final top = find.text('0 hours 1');
    expect(top, findsOneWidget);
    controller.selectCell(4, 'task');
    await t.pump();
    server.insert(0, const _Entry(1000, task: 'New'));
    isSlow = true;
    final down = t
        .stateList<ScrollableState>(find.bySubtype<Scrollable>())
        .firstWhere((scrolls) => scrolls.axisDirection == AxisDirection.down)
        .position;
    down.jumpTo(95 * 30);
    await t.pump(_soon);
    await t.pump(const Duration(milliseconds: 150));
    expect([for (final (request, _) in loads) request.first], [100]);
    // Since then somebody adds one after the other.
    Future<void> answerAll() async {
      for (final (_, answer) in loads.toList()) {
        if (answer.isCompleted) continue;
        server.insert(0, _Entry(1001 + server.length));
        answer.complete();
      }
      await t.pump(_soon);
      await t.pump(_soon);
    }

    await answerAll();
    final again = loads.length;
    expect({for (final (request, _) in loads.skip(1)) request.first}, {0, 100});
    for (var i = 0; i < 5; i++) {
      await answerAll();
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(loads, hasLength(again));
    // The keyboard is in the same row.
    expect(controller.rowAt(controller.range.value!.row)!.id, 4);
  });

  testWidgets('what waits is saved also when the grid is gone', (t) async {
    final own = RawDataGridController<_Entry>.lazy(
      rowKey: (entry) => entry.id,
      load: (_) => const RawDataGridResponse(rows: [_Entry(1)], rowCount: 1),
      save: (changes) {
        saves.add((changes, Completer()));
        return saves.last.$2.future;
      },
      columns: controller.columns,
    );
    void change(num hours) => own.change([
      RawDataGridChange(
        before: const _Entry(1),
        after: _Entry(1, hours: hours),
      ),
    ]);
    change(2);
    change(3);
    own.dispose();
    await answer(t, 0);
    expect(sent(1), ['1: 2 Draw 10 > 1: 3 Draw 10']);
    await answer(t, 1, refused: {1: 'No'});
  });

  testWidgets('without a save, people change what the app lets them', (
    t,
  ) async {
    final own = RawDataGridController<_Entry>(
      rowKey: (entry) => entry.id,
      rows: server,
      columns: controller.columns,
    );
    addTearDown(own.dispose);
    expect(own.savesChanges, isFalse);
    expect(controller.savesChanges, isTrue);
    own.update([const _Entry(3, task: 'Paint')]);
    expect(own.rows[3].task, 'Paint');
    expect(own.rows, hasLength(300));
    expect(() => own.change(const []), throwsAssertionError);
  });
}
