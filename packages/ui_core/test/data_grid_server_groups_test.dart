import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

@immutable
class _Entry {
  const _Entry(this.id, this.client, this.task, this.hours);

  final int id;
  final String client, task;
  final double hours;

  @override
  bool operator ==(Object other) =>
      other is _Entry &&
      other.id == id &&
      other.client == client &&
      other.task == task &&
      other.hours == hours;

  @override
  int get hashCode => Object.hash(id, client, task, hours);

  @override
  String toString() => '$client $task $id $hours';
}

// An answer that is given is there in the next frame.
const _soon = Duration(milliseconds: 1);

// A server with its rows, which answers when the test lets it.
class _Server {
  _Server(this.rows);

  List<_Entry> rows;
  final calls = <(RawDataGridRequest<_Entry>, Completer<void>)>[];
  bool isOffline = false;
  // Whether it gives its groups a few at a time.
  bool countsGroups = false;
  int saves = 0;
  Map<Object, String> refuses = {};

  Object? _of(_Entry row, String column) =>
      column == 'client' ? row.client : row.task;

  Map<String, Object?> _sum(Iterable<_Entry> rows) => {
    'hours': rows.fold<double>(0, (sum, row) => sum + row.hours),
  };

  RawDataGridResponse<_Entry> answer(RawDataGridRequest<_Entry> request) {
    final found = [
      for (final row in rows)
        if (request.group.entries.every((at) => _of(row, at.key) == at.value) &&
            (row.task.contains(request.query) || request.query.isEmpty))
          row,
    ];
    if (request.groupColumn case final column?) {
      final values = {for (final row in found) _of(row, column)};
      final groups = [
        for (final value in values)
          if (found.where((row) => _of(row, column) == value) case final inside)
            RawDataGridGroup(
              value,
              rowCount: inside.length,
              totals: _sum(inside),
            ),
      ];
      return RawDataGridResponse.groups(
        countsGroups
            ? [...groups.skip(request.first).take(request.count)]
            : groups,
        groupCount: countsGroups ? groups.length : null,
        totals: request.group.isEmpty ? _sum(found) : null,
      );
    }
    if (request.sortColumn == 'hours') {
      found.sort((a, b) => a.hours.compareTo(b.hours));
    }
    return RawDataGridResponse(
      rows: [...found.skip(request.first).take(request.count)],
      rowCount: found.length,
      totals: request.group.isEmpty ? _sum(found) : null,
    );
  }

  Future<RawDataGridResponse<_Entry>> load(
    RawDataGridRequest<_Entry> request,
  ) async {
    final gate = Completer<void>();
    calls.add((request, gate));
    await gate.future;
    if (isOffline) throw Exception('offline');
    return answer(request);
  }

  Future<RawDataGridSaved<_Entry>> save(
    List<RawDataGridChange<_Entry>> changes,
  ) async {
    saves++;
    final now = {
      for (final change in changes)
        if (!refuses.containsKey(change.after.id))
          change.after.id: change.after,
    };
    rows = [for (final row in rows) now[row.id] ?? row];
    return RawDataGridSaved(refused: {...refuses});
  }

  List<String> asked() => [
    for (final (request, _) in calls)
      '${request.group.values.join('/')}${request.groupColumn == null ? '' : ':${request.groupColumn}'}'
          ' ${request.first}+${request.count}',
  ];

  // Lets all that is asked be answered.
  void go() {
    for (final (_, gate) in [...calls]) {
      if (!gate.isCompleted) gate.complete();
    }
  }
}

void main() {
  late _Server server;
  late RawDataGridController<_Entry> controller;

  // Two clients with two tasks each, and some with one.
  List<_Entry> entries({int inFirst = 4}) => [
    for (var i = 0; i < inFirst; i++)
      _Entry(i, 'Harbour', i.isEven ? 'Map' : 'Offer', 1),
    for (var i = 1000; i < 1003; i++) _Entry(i, 'Library', 'Map', 2),
    const _Entry(2000, 'Studio', 'Call', 5),
  ];

  RawDataGridController<_Entry> lazy({
    List<String> groupBy = const ['client'],
    bool saves = false,
  }) {
    final controller = RawDataGridController<_Entry>.lazy(
      rowKey: (entry) => entry.id,
      groupBy: groupBy,
      load: server.load,
      save: saves ? server.save : null,
      columns: [
        RawDataGridColumn.text(
          id: 'id',
          label: 'Number',
          width: 120,
          valueOf: (entry) => 'No. ${entry.id}',
        ),
        RawDataGridColumn.text(
          id: 'client',
          label: 'Client',
          width: 100,
          valueOf: (entry) => entry.client,
          withValue: (entry, text) =>
              _Entry(entry.id, text, entry.task, entry.hours),
        ),
        RawDataGridColumn.text(
          id: 'task',
          label: 'Task',
          width: 80,
          valueOf: (entry) => entry.task,
        ),
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          width: 80,
          fractionDigits: 2,
          hasTotal: true,
          valueOf: (entry) => entry.hours,
          withValue: (entry, hours) => _Entry(
            entry.id,
            entry.client,
            entry.task,
            hours?.toDouble() ?? 0,
          ),
        ),
      ],
    );
    addTearDown(controller.dispose);
    return controller;
  }

  Future<void> show(WidgetTester t) => t.pumpWidget(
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
              headingBuilder: (context, heading) => Text(heading.column.label),
              cellBuilder: (context, cell) => Text(cell.text),
              summaryBuilder: (context, summary) => GestureDetector(
                onTap: summary.onToggle,
                child: Text(
                  [
                    ?summary.label,
                    if (summary.label != null && summary.groupedBy != null)
                      '(${summary.rowCount})',
                    if (summary.text.isNotEmpty) summary.text,
                  ].join(' '),
                ),
              ),
              placeholderBuilder: (context, placeholder) =>
                  placeholder.isLate ? const Text('waiting') : const SizedBox(),
              failureBuilder: (context, error, retry) =>
                  GestureDetector(onTap: retry, child: const Text('Again')),
            ),
          ),
        ),
      ),
    ),
  );

  // What the lines say in their first column, from top to bottom.
  List<String> lines(WidgetTester t) {
    final grid = t.getTopLeft(find.byType(RawDataGrid<_Entry>));
    final texts = [
      for (final element in find.byType(Text).evaluate())
        if (element.size case final size? when size.width > 0)
          (
            (element.renderObject! as RenderBox).localToGlobal(Offset.zero) -
                grid,
            (element.widget as Text).data!,
          ),
    ]..sort((a, b) => a.$1.dy.compareTo(b.$1.dy));
    return [
      for (final (at, text) in texts)
        if (at.dx == 0 && at.dy >= 30) text,
    ];
  }

  Future<void> come(WidgetTester t) async {
    server.go();
    await t.pump(_soon);
    await t.pump(_soon);
  }

  Future<void> begin(WidgetTester t) async {
    await show(t);
    await come(t);
  }

  ScrollPosition down(WidgetTester t) => t
      .stateList<ScrollableState>(find.bySubtype<Scrollable>())
      .firstWhere((scrolls) => scrolls.axisDirection == AxisDirection.down)
      .position;

  setUp(() {
    server = _Server(entries());
    controller = lazy();
  });

  group('groups', () {
    testWidgets('are closed at first, with their numbers and the totals', (
      t,
    ) async {
      await show(t);
      expect(server.asked(), [':client 0+100']);
      await come(t);
      expect(lines(t), ['Harbour (4)', 'Library (3)', 'Studio (1)', 'Total']);
      expect(find.text('4.00'), findsOneWidget);
      expect(find.text('6.00'), findsOneWidget);
      expect(find.text('15.00'), findsOneWidget);
      expect(controller.rowCount, 4);
      expect(server.calls, hasLength(1));
    });

    testWidgets('have all their rows as soon as people open them', (t) async {
      server.rows = entries(inFirst: 250);
      await begin(t);
      await t.tap(find.text('Library (3)'));
      await t.pump(_soon);
      expect(server.asked().skip(1), ['Library 0+100']);
      expect(server.calls.last.$1.group, {'client': 'Library'});
      expect(server.calls.last.$1.groupColumn, isNull);
      // At full length, before they are there.
      expect(controller.rowCount, 7);
      await come(t);
      expect(lines(t), [
        'Harbour (250)',
        'Library (3)',
        'No. 1000',
        'No. 1001',
        'No. 1002',
        'Studio (1)',
        'Total',
      ]);
      await t.tap(find.text('Harbour (250)'));
      await t.pump(_soon);
      expect(controller.rowCount, 257);
      await come(t);
      expect(lines(t).take(3), ['Harbour (250)', 'No. 0', 'No. 1']);
      // A second time nothing is asked.
      final calls = server.calls.length;
      await t.tap(find.text('Harbour (250)'));
      await t.pump(_soon);
      expect(controller.rowCount, 7);
      await t.tap(find.text('Harbour (250)'));
      await t.pump(const Duration(milliseconds: 200));
      expect(lines(t)[1], 'No. 0');
      expect(server.calls, hasLength(calls));
    });

    testWidgets('in groups are loaded one level after the other', (t) async {
      controller = lazy(groupBy: ['client', 'task']);
      await begin(t);
      await t.tap(find.text('Harbour (4)'));
      await come(t);
      await come(t);
      expect(server.asked().skip(1), ['Harbour:task 0+100']);
      expect(lines(t), [
        'Harbour (4)',
        'Map (2)',
        'Offer (2)',
        'Library (3)',
        'Studio (1)',
        'Total',
      ]);
      await t.tap(find.text('Offer (2)'));
      await come(t);
      expect(server.calls.last.$1.group, {
        'client': 'Harbour',
        'task': 'Offer',
      });
      await come(t);
      expect(lines(t).skip(2).take(4), [
        'Offer (2)',
        'No. 1',
        'No. 3',
        'Library (3)',
      ]);
    });

    testWidgets('open all at once, and two requests at a time', (t) async {
      server.rows = [
        for (var i = 0; i < 2000; i++) _Entry(i, 'Client ${i ~/ 2}', 'Map', 1),
      ];
      controller = lazy()..expandAll();
      await begin(t);
      expect(controller.rowCount, 3001);
      expect(server.asked().skip(1), ['Client 0 0+100', 'Client 1 0+100']);
      for (var i = 0; i < 10; i++) {
        await come(t);
      }
      expect(lines(t).take(7), [
        'Client 0 (2)',
        'No. 0',
        'No. 1',
        'Client 1 (2)',
        'No. 2',
        'No. 3',
        'Client 2 (2)',
      ]);
      // Not what people scroll past.
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 110));
        await come(t);
      }
      // A slow server: then it matters.
      down(t).jumpTo(600);
      await t.pump(const Duration(milliseconds: 110));
      await t.pump(const Duration(milliseconds: 110));
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 30));
        await come(t);
      }
      final calls = server.calls.length;
      for (var i = 1; i < 20; i++) {
        down(t).jumpTo(i * 4000);
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(server.calls, hasLength(calls));
      controller.collapseAll();
      await t.pump();
      expect(controller.rowCount, 1001);
      await t.pump(const Duration(milliseconds: 200));
      await come(t);
    });

    testWidgets('may come a few at a time', (t) async {
      server
        ..rows = [
          for (var i = 0; i < 250; i++) _Entry(i, 'Client $i', 'Map', 1),
        ]
        ..countsGroups = true;
      await begin(t);
      expect(controller.rowCount, 251);
      down(t).jumpTo(200 * 30);
      await t.pump(const Duration(milliseconds: 110));
      await t.pump(_soon);
      await come(t);
      expect(lines(t).first, 'Client 200 (1)');
      await t.pump(const Duration(milliseconds: 110));
      await come(t);
    });

    testWidgets('that are not there are no rows, and the other way round', (
      t,
    ) async {
      controller = RawDataGridController<_Entry>.lazy(
        rowKey: (entry) => entry.id,
        groupBy: const ['client'],
        load: (request) => const RawDataGridResponse(rows: [], rowCount: 0),
        columns: controller.columns,
      );
      addTearDown(controller.dispose);
      await show(t);
      expect(
        t.takeException().toString(),
        contains('answer with RawDataGridResponse.groups'),
      );
    });

    testWidgets('say why they could not be opened', (t) async {
      await begin(t);
      server.isOffline = true;
      await t.tap(find.text('Library (3)'));
      await come(t);
      expect(find.text('Again'), findsOneWidget);
      expect(lines(t).first, 'Harbour (4)');
      server.isOffline = false;
      await t.tap(find.text('Again'));
      await come(t);
      expect(find.text('Again'), findsNothing);
      expect(lines(t)[2], 'No. 1000');
    });

    testWidgets('have a name of their own where the value is an id', (t) async {
      final requests = <Map<String, Object?>>[];
      controller = RawDataGridController<_Entry>.lazy(
        rowKey: (entry) => entry.id,
        groupBy: const ['client'],
        load: (request) {
          requests.add(request.group);
          return request.groupColumn == null
              ? const RawDataGridResponse(
                  rows: [_Entry(1, 'Harbour', 'Map', 1)],
                  rowCount: 1,
                )
              : const RawDataGridResponse.groups([
                  RawDataGridGroup(17, rowCount: 1, label: 'Harbour'),
                  RawDataGridGroup(null, rowCount: 1),
                ]);
        },
        columns: controller.columns,
      );
      addTearDown(controller.dispose);
      await show(t);
      await t.pump();
      // No totals were given.
      expect(lines(t), ['Harbour (1)', 'Empty (1)']);
      await t.tap(find.text('Harbour (1)'));
      await t.pump();
      expect(requests.last, {'client': 17});
      expect(lines(t), ['Harbour (1)', 'No. 1', 'Empty (1)']);
    });
  });

  group('another search', () {
    testWidgets('leaves the lines for the new ones, and the groups open', (
      t,
    ) async {
      await begin(t);
      await t.tap(find.text('Harbour (4)'));
      await come(t);
      controller.query = 'Offer';
      await t.pump(const Duration(milliseconds: 210));
      // Those from before are still there.
      expect(lines(t).take(2), ['Harbour (4)', 'No. 0']);
      server.go();
      await t.pump(_soon);
      expect(lines(t).take(2), ['Harbour (4)', 'No. 0']);
      await come(t);
      expect(lines(t), ['Harbour (2)', 'No. 1', 'No. 3', 'Total']);
      expect(find.text('2.00'), findsNWidgets(2));
      controller.query = '';
      await t.pump(const Duration(milliseconds: 210));
      // A server that takes long: the line of the totals stays, without them.
      await t.pump(const Duration(milliseconds: 310));
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('2.00'), findsNothing);
      for (var i = 0; i < 3; i++) {
        await come(t);
      }
      expect(lines(t).take(2), ['Harbour (4)', 'No. 0']);
    });

    testWidgets('keeps people at the top, also with a row that stands '
        'elsewhere then', (t) async {
      server.rows = [
        for (var i = 0; i < 50; i++) _Entry(i, 'Harbour', 'Map', 50.0 - i),
      ];
      controller = lazy(groupBy: const []);
      await begin(t);
      await t.tap(find.text('No. 2'));
      controller.sortBy('hours');
      expect(controller.range.value!.row, 0);
      await t.pump(const Duration(milliseconds: 50));
      controller.selectCell(1, 'id');
      await come(t);
      expect(lines(t).first, 'No. 49');
      expect(controller.range.value!.row, 1);
      expect(down(t).pixels, 0);
      await t.pump(const Duration(milliseconds: 300));
    });

    testWidgets('by other groups, or by none', (t) async {
      await begin(t);
      controller.groupBy = const ['task'];
      await t.pump();
      for (var i = 0; i < 2; i++) {
        await come(t);
      }
      expect(lines(t), ['Map (5)', 'Offer (2)', 'Call (1)', 'Total']);
      controller.groupBy = const [];
      await t.pump();
      for (var i = 0; i < 2; i++) {
        await come(t);
      }
      expect(server.asked().last, ' 0+100');
      expect(lines(t).take(2), ['No. 0', 'No. 1']);
      expect(controller.rowCount, 9);
      expect(find.text('15.00'), findsOneWidget);
    });
  });

  group('the keyboard', () {
    testWidgets('opens and closes them, and goes to the group that it was in', (
      t,
    ) async {
      await begin(t);
      await t.tap(find.text('Studio (1)'), warnIfMissed: false);
      await t.pump();
      controller.selectCell(1, 'id');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(controller.rowCount, greaterThan(5));
      await come(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(controller.rowAt(controller.range.value!.row)!.id, 1001);
      controller.collapseAll();
      await t.pump();
      expect(controller.range.value!.row, 1);
      await come(t);
    });

    testWidgets('stays with its row when rows come above it', (t) async {
      await begin(t);
      controller.selectCell(2, 'id');
      controller.expandAll();
      await t.pump();
      expect(controller.range.value!.row, 2 + 4 + 3);
      for (var i = 0; i < 4; i++) {
        await come(t);
      }
      expect(controller.range.value!.row, 9);
      expect(controller.rowAt(9), isNull);
      expect(controller.rowAt(10)!.id, 2000);
    });
  });

  group('what people see', () {
    testWidgets('stays where it is when groups above it grow', (t) async {
      server.rows = [
        for (var i = 0; i < 400; i++)
          _Entry(i, 'Client ${i ~/ 20}', 'Task ${i % 5}', 1),
      ];
      controller = lazy(groupBy: ['client', 'task'])..expandAll();
      await show(t);
      await come(t);
      // Into the middle, where nothing is known of what is above.
      down(t).jumpTo(20 * 30);
      await t.pump(const Duration(milliseconds: 110));
      await t.pump(_soon);
      // Only what comes above is answered now.
      final first = lines(t).firstWhere((line) => line.startsWith('Client'));
      final at = t.getTopLeft(find.text(first)).dy;
      for (var i = 0; i < 30; i++) {
        await come(t);
        await t.pump(const Duration(milliseconds: 110));
      }
      expect(t.getTopLeft(find.text(first)).dy, at);
    });
  });

  group('changes', () {
    setUp(() => controller = lazy(saves: true));

    Future<void> change(WidgetTester t, _Entry after) async {
      final before = server.rows.firstWhere((row) => row.id == after.id);
      controller.change([RawDataGridChange(before: before, after: after)]);
      await t.pump(_soon);
    }

    testWidgets('make the server add up again', (t) async {
      await begin(t);
      await t.tap(find.text('Harbour (4)'));
      await come(t);
      final calls = server.calls.length;
      await change(t, const _Entry(0, 'Harbour', 'Map', 9));
      await t.pump(_soon);
      expect(find.text('9.00'), findsOneWidget);
      // Only the numbers: the rows are as they were saved.
      expect(server.asked().skip(calls), [':client 0+100']);
      expect(find.text('4.00'), findsOneWidget);
      await come(t);
      expect(find.text('12.00'), findsOneWidget);
      expect(find.text('23.00'), findsOneWidget);
      expect(server.calls, hasLength(calls + 1));
    });

    testWidgets('that are refused change no totals', (t) async {
      await begin(t);
      await t.tap(find.text('Harbour (4)'));
      await come(t);
      final calls = server.calls.length;
      server.refuses = {0: 'No'};
      await change(t, const _Entry(0, 'Harbour', 'Map', 9));
      await t.pump(_soon);
      expect(server.calls, hasLength(calls));
    });

    testWidgets('of many rows one after the other ask once at a time', (
      t,
    ) async {
      await begin(t);
      await t.tap(find.text('Harbour (4)'));
      await come(t);
      final calls = server.calls.length;
      for (var i = 0; i < 20; i++) {
        controller.update([_Entry(0, 'Harbour', 'Map', i + 0.0)]);
        server.rows[0] = _Entry(0, 'Harbour', 'Map', i + 0.0);
        await t.pump(const Duration(milliseconds: 50));
        if (i.isOdd) server.go();
      }
      await come(t);
      expect(server.calls.length - calls, lessThanOrEqualTo(2));
      // And the last ones count.
      await t.pump(const Duration(seconds: 1));
      await come(t);
      expect(find.text('22.00'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('of what the groups are made by move the row, once people '
        'leave it', (t) async {
      await begin(t);
      await t.tap(find.text('Harbour (4)'));
      await come(t);
      await t.tap(find.text('Library (3)'));
      await come(t);
      controller.selectCell(2, 'client');
      await change(t, const _Entry(1, 'Library', 'Offer', 1));
      await come(t);
      // Still under the keyboard.
      expect(controller.rowAt(2)!.id, 1);
      expect(lines(t).first, 'Harbour (4)');
      controller.selectCell(3, 'client');
      for (var i = 0; i < 5; i++) {
        await come(t);
      }
      expect(lines(t), [
        'Harbour (3)',
        'No. 0',
        'No. 2',
        'No. 3',
        'Library (4)',
        'No. 1',
        'No. 1000',
        'No. 1001',
        'No. 1002',
        'Studio (1)',
        'Total',
      ]);
      expect(controller.rowAt(controller.range.value!.row)!.id, 2);
    });

    testWidgets('of somebody else show in the count of a group, and then in '
        'it', (t) async {
      await begin(t);
      await t.tap(find.text('Library (3)'));
      await come(t);
      server.rows = [...server.rows, const _Entry(1003, 'Library', 'Map', 2)];
      controller.reload();
      for (var i = 0; i < 4; i++) {
        await come(t);
      }
      expect(lines(t).skip(1).take(5), [
        'Library (4)',
        'No. 1000',
        'No. 1001',
        'No. 1002',
        'No. 1003',
      ]);
    });

    testWidgets('without groups ask for the totals alone', (t) async {
      controller = lazy(groupBy: const [], saves: true);
      await begin(t);
      expect(find.text('15.00'), findsOneWidget);
      await change(t, const _Entry(0, 'Harbour', 'Map', 9));
      await t.pump(_soon);
      expect(server.asked().skip(1), [' 0+0']);
      await come(t);
      expect(find.text('23.00'), findsOneWidget);
      // That of the row that was changed too.
      expect(find.text('9.00'), findsOneWidget);
    });
  });

  group('copying', () {
    late List<String> copied;

    setUp(() {
      copied = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied.add((call.arguments as Map)['text'] as String);
            }
            return null;
          });
    });

    testWidgets('fetches what is missing in open groups, and has their '
        'numbers', (t) async {
      server.rows = entries(inFirst: 250);
      await begin(t);
      controller.expandAll();
      await t.pump();
      controller
        ..selectCell(0, 'id')
        ..selectCell(controller.rowCount - 1, 'hours', extend: true);
      unawaited(controller.copy());
      for (var i = 0; i < 12 && copied.isEmpty; i++) {
        await come(t);
      }
      final rows = copied.single.split('\n');
      expect(rows, hasLength(1 + 250 + 1 + 3 + 1 + 1 + 1));
      expect(rows.first, startsWith('Harbour'));
      expect(rows.first, endsWith('250.00'));
      expect(rows[1], 'No. 0\tHarbour\tMap\t1.00');
      expect(rows[250], 'No. 249\tHarbour\tOffer\t1.00');
      expect(rows[251], startsWith('Library'));
      expect(rows.last, startsWith('Total'));
      await t.pump(const Duration(milliseconds: 200));
      await come(t);
    });

    testWidgets('knows how many groups are in a group only then', (t) async {
      controller = lazy(groupBy: ['client', 'task']);
      await begin(t);
      controller.expandAll();
      await t.pump();
      controller
        ..selectCell(0, 'id')
        ..selectCell(controller.rowCount - 1, 'id', extend: true);
      unawaited(controller.copy());
      for (var i = 0; i < 20 && copied.isEmpty; i++) {
        await come(t);
      }
      expect(copied.single.split('\n'), [
        'Harbour',
        'Map',
        'No. 0',
        'No. 2',
        'Offer',
        'No. 1',
        'No. 3',
        'Library',
        'Map',
        'No. 1000',
        'No. 1001',
        'No. 1002',
        'Studio',
        'Call',
        'No. 2000',
        'Total',
      ]);
      await t.pump(const Duration(milliseconds: 200));
      await come(t);
    });
  });
}
