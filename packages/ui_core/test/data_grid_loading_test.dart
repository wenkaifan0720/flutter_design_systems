import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Entry {
  const _Entry(this.id, [this.name = 'Entry']);

  final int id;
  final String name;

  @override
  String toString() => '$name $id';
}

// An answer that is given is there in the next frame.
const _soon = Duration(milliseconds: 1);

// A request that waits for its answer.
class _Call {
  _Call(this.request);

  final RawDataGridRequest<_Entry> request;
  final answer = Completer<RawDataGridResponse<_Entry>>();

  void give(List<_Entry> rows, {int? total}) =>
      answer.complete(RawDataGridResponse(rows: rows, rowCount: total));

  // What is asked for, of so many.
  void all({int? total = 100000, String name = 'Entry'}) => give([
    for (
      var i = request.first;
      i < request.first + request.count && i < (total ?? 1 << 40);
      i++
    )
      _Entry(i, name),
  ], total: total);
}

void main() {
  late List<_Call> calls;
  late RawDataGridController<_Entry> controller;
  late List<(int, String)> waiting;
  late List<Object> errors;

  List<(int, int)> asked() => [
    for (final call in calls) (call.request.first, call.request.count),
  ];

  RawDataGridController<_Entry> lazy([
    FutureOr<RawDataGridResponse<_Entry>> Function(
      RawDataGridRequest<_Entry> request,
    )?
    load,
  ]) {
    final controller = RawDataGridController<_Entry>.lazy(
      rowKey: (entry) => entry.id,
      load:
          load ??
          (request) {
            calls.add(_Call(request));
            return calls.last.answer.future;
          },
      columns: [
        RawDataGridColumn.number(
          id: 'id',
          label: 'Number',
          width: 120,
          valueOf: (entry) => entry.id,
        ),
        RawDataGridColumn.text(
          id: 'name',
          label: 'Name',
          width: 160,
          valueOf: (entry) => entry.toString(),
        ),
      ],
    );
    addTearDown(controller.dispose);
    return controller;
  }

  Future<void> show(
    WidgetTester t, {
    bool tells = true,
    Widget Function(Widget child)? around,
  }) {
    final grid = RawDataGrid<_Entry>(
      controller: controller,
      semanticLabel: 'Entries',
      rowExtent: 30,
      headingBuilder: (context, heading) => Text(heading.column.label),
      cellBuilder: (context, cell) => Text(cell.text),
      placeholderBuilder: (context, placeholder) {
        final RawDataGridPlaceholder(:index, :column, :isLate) = placeholder;
        if (!isLate) return const SizedBox();
        waiting.add((index, column.id));
        return Text('waiting $index ${column.id}');
      },
      failureBuilder: !tells
          ? null
          : (context, error, retry) {
              errors.add(error);
              return Row(
                children: [
                  const Text('Failed'),
                  RawButton(
                    onPressed: retry,
                    semanticLabel: 'Again',
                    builder: (context, states, child) => const Text('Again'),
                  ),
                ],
              );
            },
    );
    return t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay.wrap(
          child: Center(
            child: SizedBox(
              width: 400,
              height: 330,
              child: around?.call(grid) ?? grid,
            ),
          ),
        ),
      ),
    );
  }

  // That of the rows, and not that of the field which has the keyboard.
  ScrollPosition down(WidgetTester t) => t
      .stateList<ScrollableState>(find.bySubtype<Scrollable>())
      .firstWhere((scrolls) => scrolls.axisDirection == AxisDirection.down)
      .position;

  setUp(() {
    calls = [];
    waiting = [];
    errors = [];
    controller = lazy();
  });

  group('asking', () {
    testWidgets('for the first rows at once, and the grid is as long as the '
        'server says', (t) async {
      await show(t);
      expect(asked(), [(0, 100)]);
      expect(find.text('0'), findsNothing);
      calls.single.all();
      await t.pump(_soon);
      expect(find.text('Entry 0'), findsOneWidget);
      expect(find.text('Entry 9'), findsOneWidget);
      expect(controller.rowCount, 100000);
      expect(controller.rows, hasLength(100));
      expect(down(t).maxScrollExtent, 100000 * 30 - 300);
    });

    testWidgets('only for what people stop at', (t) async {
      await show(t);
      calls.single.all();
      await t.pump(const Duration(milliseconds: 50));
      // A slow server: then it matters.
      down(t).jumpTo(100 * 30);
      await t.pump(const Duration(milliseconds: 110));
      await t.pump(const Duration(milliseconds: 110));
      calls.last.all();
      await t.pump(_soon);
      calls.clear();
      for (var i = 1; i < 60; i++) {
        down(t).jumpTo(i * 40000);
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(asked(), isEmpty);
      await t.pump(const Duration(milliseconds: 100));
      expect(asked(), [(59 * 40000 ~/ 30 ~/ 100 * 100, 100)]);
      await t.pump(const Duration(milliseconds: 100));
    });

    testWidgets('for the next ones before people see them, two at a time', (
      t,
    ) async {
      await show(t);
      calls.single.all();
      await t.pump(_soon);
      // At the end of the second part, a screen before the third.
      down(t).jumpTo(185 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      expect(asked().skip(1), [(100, 100), (200, 100)]);
      down(t).jumpTo(1095 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      expect(calls, hasLength(3));
      calls[1].all();
      await t.pump(_soon);
      expect(asked().skip(3), [(1000, 100)]);
      calls[2].all();
      await t.pump(_soon);
      expect(asked().skip(4), [(1100, 100)]);
      await t.pump(const Duration(milliseconds: 100));
    });

    testWidgets('for the rest, where fewer rows came', (t) async {
      await show(t);
      calls.single.give([for (var i = 0; i < 40; i++) _Entry(i)], total: 90);
      await t.pump(_soon);
      expect(controller.rowCount, 90);
      await t.pump(const Duration(milliseconds: 110));
      expect(asked().last, (40, 60));
      expect(calls.last.request.after!.id, 39);
      calls.last.all(total: 90);
      await t.pump(_soon);
      expect(controller.rows, hasLength(90));
      await t.pump(const Duration(seconds: 1));
      expect(calls, hasLength(2));
    });

    testWidgets('one part after the other, where nobody knows how many there '
        'are', (t) async {
      await show(t);
      expect(calls.single.request.after, isNull);
      calls.single.all(total: null);
      await t.pump(_soon);
      expect(controller.rowCount, 200);
      // To the end, which isn't the end.
      down(t).jumpTo(down(t).maxScrollExtent);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      expect(asked().skip(1), [(100, 100)]);
      expect(calls.last.request.after!.id, 99);
      calls.last.give([for (var i = 100; i < 130; i++) _Entry(i)]);
      await t.pump(_soon);
      expect(controller.rowCount, 130);
      expect(find.text('Entry 129'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      expect(calls, hasLength(2));
    });

    testWidgets('of a million rows, and every one is where it belongs', (
      t,
    ) async {
      controller = lazy();
      await show(t);
      calls.single.all(total: 1000000);
      await t.pump(_soon);
      down(t).jumpTo(down(t).maxScrollExtent);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      calls.last.all(total: 1000000);
      await t.pump(_soon);
      expect(find.text('Entry 999999'), findsOneWidget);
      expect(
        t.getBottomLeft(find.text('Entry 999999')).dy,
        lessThanOrEqualTo(t.getBottomLeft(find.byType(RawDataGrid<_Entry>)).dy),
      );
      await t.tap(find.text('Entry 999995'));
      await t.pump(_soon);
      expect(controller.range.value!.row, 999995);
    });
  });

  group('answers', () {
    testWidgets('that come in another order land in their rows', (t) async {
      await show(t);
      calls.single.all();
      await t.pump(_soon);
      down(t).jumpTo(195 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      expect(asked().skip(1), [(100, 100), (200, 100)]);
      calls[2].all();
      await t.pump(_soon);
      expect(find.text('Entry 200'), findsOneWidget);
      expect(find.text('Entry 199'), findsNothing);
      calls[1].all();
      await t.pump(_soon);
      expect(find.text('Entry 199'), findsOneWidget);
    });

    testWidgets('to another sort are not used', (t) async {
      await show(t);
      calls.single.all();
      await t.pump(_soon);
      down(t).jumpTo(300 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      final late = calls.last;
      controller.sort('name');
      await t.pump(_soon);
      expect(down(t).pixels, 0);
      final RawDataGridRequest(:first, :sortColumn, :sortDirection) =
          calls.last.request;
      expect(
        (first, sortColumn, sortDirection),
        (0, 'name', RawSortDirection.ascending),
      );
      // The ones from before stay a moment.
      expect(find.text('Entry 0'), findsOneWidget);
      calls.last.all(name: 'Sorted');
      late.all(name: 'Late');
      await t.pump(_soon);
      expect(find.text('Sorted 0'), findsOneWidget);
      down(t).jumpTo(300 * 30);
      await t.pump(_soon);
      expect(find.textContaining('Late'), findsNothing);
      expect(find.textContaining('Entry'), findsNothing);
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets(
      'that take long: first the rows from before, then waiting ones',
      (t) async {
        await show(t);
        calls.single.all();
        await t.pump(_soon);
        controller.sort('name');
        await t.pump(const Duration(milliseconds: 290));
        expect(find.text('Entry 0'), findsOneWidget);
        await t.pump(const Duration(milliseconds: 20));
        expect(find.text('Entry 0'), findsNothing);
        expect(find.text('waiting 0 id'), findsOneWidget);
        calls.last.all(name: 'Sorted');
        await t.pump(_soon);
        expect(find.text('Sorted 0'), findsOneWidget);
      },
    );

    testWidgets('to what people search for, once they stop typing', (t) async {
      await show(t);
      calls.single.all();
      await t.pump(const Duration(milliseconds: 50));
      // So that the server isn't quick.
      controller.reload();
      await t.pump(const Duration(milliseconds: 50));
      calls.last.all();
      await t.pump(_soon);
      calls.clear();
      for (final text in ['l', 'li', 'lib']) {
        controller.query = text;
        await t.pump(const Duration(milliseconds: 90));
      }
      expect(calls, isEmpty);
      await t.pump(const Duration(milliseconds: 120));
      expect(calls.single.request.query, 'lib');
      calls.single.give([const _Entry(7, 'Library')], total: 1);
      await t.pump(_soon);
      expect(controller.rowCount, 1);
      expect(find.text('Library 7'), findsOneWidget);
      expect(find.textContaining('Entry'), findsNothing);
      // And nothing at all.
      controller.query = 'libx';
      await t.pump(const Duration(milliseconds: 210));
      calls.last.give([], total: 0);
      await t.pump(_soon);
      expect(controller.rowCount, 0);
      await t.pump(const Duration(seconds: 1));
      expect(calls, hasLength(2));
    });

    testWidgets('after the grid is gone do nothing', (t) async {
      final controller = RawDataGridController<_Entry>.lazy(
        rowKey: (entry) => entry.id,
        load: (request) {
          calls.add(_Call(request));
          return calls.last.answer.future;
        },
        columns: [],
      );
      controller
        ..reload()
        ..dispose();
      calls.last.all();
      await t.pump(_soon);
    });

    testWidgets('that come at once are there in the first frame', (t) async {
      final heard = <int>[];
      controller = lazy(
        (request) => RawDataGridResponse(
          rows: [
            for (var i = request.first; i < request.first + request.count; i++)
              _Entry(i),
          ],
          rowCount: 100000,
        ),
      )..addListener(() => heard.add(0));
      // Who listens above is being built at that moment.
      await show(
        t,
        around: (grid) => ListenableBuilder(
          listenable: controller,
          builder: (context, child) => child!,
          child: grid,
        ),
      );
      expect(find.text('Entry 0'), findsOneWidget);
      expect(heard, isNotEmpty);
      for (var i = 1; i < 60; i++) {
        down(t).jumpTo(i * 40000);
        await t.pump(const Duration(milliseconds: 16));
        expect(find.text('Entry ${i * 40000 ~/ 30 + 1}'), findsOneWidget);
      }
      expect(waiting, isEmpty);
    });

    testWidgets('of a database on the device never let anything flicker', (
      t,
    ) async {
      var count = 0;
      controller = lazy((request) async {
        count++;
        await Future<void>.delayed(const Duration(milliseconds: 2));
        return RawDataGridResponse(
          rows: [
            for (var i = request.first; i < request.first + request.count; i++)
              _Entry(i),
          ],
          rowCount: 1000000,
        );
      });
      await show(t);
      await t.pump(const Duration(milliseconds: 3));
      expect(find.text('Entry 0'), findsOneWidget);
      // People scroll by a screen, and it is there in the next frame.
      for (var i = 1; i < 60; i++) {
        down(t).jumpTo(i * 40000);
        await t.pump(const Duration(milliseconds: 3));
        expect(find.text('Entry ${i * 40000 ~/ 30 + 1}'), findsOneWidget);
      }
      expect(count, greaterThan(59));
      expect(waiting, isEmpty);
      controller.sort('name');
      await t.pump(_soon);
      expect(find.text('Entry 0'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 3));
      expect(waiting, isEmpty);
    });

    testWidgets('of a database leave the rows from before until they come', (
      t,
    ) async {
      var wait = const Duration(milliseconds: 2);
      controller = lazy((request) async {
        await Future<void>.delayed(wait);
        return RawDataGridResponse(
          rows: [
            for (var i = request.first; i < request.first + request.count; i++)
              _Entry(i),
          ],
          rowCount: 1000000,
        );
      });
      // The first row that is seen, where all ten are there.
      int shown() {
        final ids = [
          for (final text in t.widgetList<Text>(find.textContaining('Entry ')))
            if (t.getTopLeft(find.text(text.data!)) case Offset(:final dy)
                when dy >= 165 && dy < 465)
              int.parse(text.data!.substring(6)),
        ]..sort();
        expect(ids, [for (var i = 0; i < 10; i++) ids.first + i]);
        return ids.first;
      }

      await show(t);
      await t.pump(const Duration(milliseconds: 3));
      expect(shown(), 0);
      // A frame that comes sooner than they do.
      down(t).jumpTo(30000);
      await t.pump(_soon);
      expect(shown(), 0);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(milliseconds: 2));
      expect(shown(), 1000);
      // Who doesn't stop sees where they were a moment ago.
      for (var i = 2; i < 40; i++) {
        down(t).jumpTo(i * 30000);
        await t.pump(_soon);
        expect(shown(), inInclusiveRange((i - 5) * 1000, i * 1000));
      }
      await t.pump(const Duration(milliseconds: 5));
      expect(shown(), 39000);
      // It doesn't wait for long.
      wait = const Duration(milliseconds: 50);
      down(t).jumpTo(3000000);
      await t.pump(const Duration(milliseconds: 15));
      expect(shown(), 39000);
      await t.pump(const Duration(milliseconds: 10));
      expect(find.textContaining('Entry '), findsNothing);
      await t.pump(const Duration(milliseconds: 50));
      expect(shown(), 100000);
      await t.pump(const Duration(milliseconds: 200));
    });
  });

  group('waiting', () {
    testWidgets('shows after a tenth of a second', (t) async {
      await show(t);
      await t.pump(const Duration(milliseconds: 90));
      expect(waiting, isEmpty);
      await t.pump(const Duration(milliseconds: 20));
      expect(find.text('waiting 0 id'), findsOneWidget);
      expect(find.text('waiting 9 name'), findsOneWidget);
      calls.single.all();
      await t.pump(_soon);
      expect(find.textContaining('waiting'), findsNothing);
    });

    testWidgets('people go on with the keys, and nothing is copied or opened', (
      t,
    ) async {
      final copied = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      await show(t);
      calls.single.all();
      await t.pump(_soon);
      await t.tap(find.text('Entry 2'));
      await t.pump(_soon);
      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.sendKeyEvent(LogicalKeyboardKey.keyC);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await t.pump(_soon);
      expect(controller.range.value!.row, 99999);
      expect(controller.rowAt(99999), isNull);
      expect(copied, isEmpty);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 110));
      expect(controller.range.value!.row, 99998);
      calls.last.all();
      await t.pump(_soon);
      expect(controller.range.value!.row, 99998);
      expect(controller.rowAt(99998)!.id, 99998);
    });
  });

  group('failing', () {
    testWidgets('says so in the place of the rows, and tries again', (t) async {
      await show(t);
      calls.single.all();
      await t.pump(_soon);
      down(t).jumpTo(96 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      calls.last.answer.completeError(Exception('offline'));
      await t.pump(_soon);
      expect(errors.last.toString(), contains('offline'));
      expect(find.text('Entry 99'), findsOneWidget);
      // Under the last row that is there.
      final grid = t.getTopLeft(find.byType(RawDataGrid<_Entry>)).dy;
      expect(t.getTopLeft(find.text('Failed')).dy, grid + 30 + 4 * 30);
      await t.pump(const Duration(seconds: 1));
      expect(calls, hasLength(2));
      // It stays in sight while the rows are.
      down(t).jumpTo(150 * 30);
      await t.pump(_soon);
      expect(t.getTopLeft(find.text('Failed')).dy, grid + 30);
      await t.tap(find.text('Again'));
      await t.pump(_soon);
      expect(asked().last, (100, 100));
      expect(find.text('Failed'), findsNothing);
      calls.last.all();
      await t.pump(_soon);
      expect(find.text('Entry 150'), findsOneWidget);
    });

    testWidgets('of what people come back to is tried again by itself', (
      t,
    ) async {
      await show(t);
      calls.single.all();
      await t.pump(_soon);
      down(t).jumpTo(500 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      while (calls.any((call) => !call.answer.isCompleted)) {
        for (final call in calls) {
          if (call.answer.isCompleted) continue;
          call.answer.completeError(Exception('offline'));
        }
        await t.pump(const Duration(milliseconds: 110));
      }
      expect(find.text('Failed'), findsOneWidget);
      down(t).jumpTo(0);
      await t.pump(_soon);
      expect(find.text('Failed'), findsNothing);
      calls.clear();
      down(t).jumpTo(500 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      expect(asked().first, (500, 100));
      await t.pump(const Duration(milliseconds: 100));
    });

    testWidgets('of the first rows, or of a search', (t) async {
      await show(t);
      calls.single.answer.completeError(Exception('offline'));
      await t.pump(_soon);
      expect(find.text('Failed'), findsOneWidget);
      controller.retry();
      await t.pump(_soon);
      calls.last.all();
      await t.pump(_soon);
      expect(find.text('Entry 0'), findsOneWidget);
      controller.query = 'x';
      await t.pump(const Duration(milliseconds: 210));
      calls.last.answer.completeError(Exception('offline'));
      await t.pump(_soon);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('Entry 0'), findsNothing);
    });

    testWidgets(
      'without a builder is reported, and so is a fault in the code',
      (t) async {
        await show(t, tells: false);
        calls.single.answer.completeError(Exception('offline'));
        await t.pump(_soon);
        expect(t.takeException().toString(), contains('offline'));
        controller = lazy((request) => throw StateError('a fault'));
        await show(t);
        expect(t.takeException(), isStateError);
        await t.pump(_soon);
        expect(find.text('Failed'), findsOneWidget);
      },
    );

    testWidgets('an answer without the rows it promises is a failure', (
      t,
    ) async {
      await show(t);
      calls.single.give([], total: 50);
      await t.pump(_soon);
      expect(t.takeException(), isStateError);
      expect(find.text('Failed'), findsOneWidget);
    });
  });

  testWidgets('loading anew keeps people where they are, with their row', (
    t,
  ) async {
    await show(t);
    calls.single.all();
    await t.pump(_soon);
    down(t).jumpTo(20 * 30);
    await t.pump(_soon);
    await t.tap(find.text('Entry 25'));
    await t.pump(_soon);
    final at = t.getTopLeft(find.text('Entry 25'));
    controller.reload();
    await t.pump(_soon);
    expect(find.text('Entry 25'), findsOneWidget);
    // Somebody has added three.
    calls.last.give([for (var i = -3; i < 97; i++) _Entry(i)], total: 100003);
    await t.pump(_soon);
    expect(controller.rowCount, 100003);
    expect(controller.range.value!.row, 28);
    await t.pump(_soon);
    expect(t.getTopLeft(find.text('Entry 25')), at);
    // With other rows they are at the top.
    controller.reload(fromTop: true);
    await t.pump(_soon);
    expect(down(t).pixels, 0);
    expect(controller.range.value!.row, 0);
    calls.last.all(name: 'Other');
    await t.pump(_soon);
    expect(find.text('Other 0'), findsOneWidget);
  });

  testWidgets(
    'a screen reader hears that rows are loading, then what is there, '
    'and what failed',
    (t) async {
      final semantics = t.ensureSemantics();
      final heard = t.takeAnnouncements;
      await show(t);
      calls.single.all();
      await t.pump(_soon);
      await t.tap(find.text('Entry 0'));
      await t.pump(const Duration(milliseconds: 300));
      heard();
      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await t.pump(const Duration(milliseconds: 110));
      expect(heard().map((said) => said.message), [
        'Loading, 100000 of 100000',
      ]);
      expect(find.semantics.byLabel('Loading'), findsWidgets);
      calls.last.all();
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      expect(heard().single.message, contains('Entry 99999'));
      down(t).jumpTo(500 * 30);
      await t.pump(_soon);
      await t.pump(const Duration(milliseconds: 110));
      calls.last.answer.completeError(Exception('offline'));
      await t.pump(_soon);
      expect(heard().last.message, "Couldn't load results");
      await t.pump(const Duration(milliseconds: 100));
      semantics.dispose();
    },
  );
}
