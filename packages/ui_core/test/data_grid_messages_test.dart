import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

typedef _Entry = ({int id, String task, num? hours});

void main() {
  late List<RawDataGridMessage> messages;
  late List<String> over;
  late String? copied;

  setUp(() {
    messages = [];
    over = [];
    copied = null;
  });

  List<RawDataGridColumn<_Entry>> columns() => [
    RawDataGridColumn.text(
      id: 'task',
      label: 'Task',
      width: 200,
      valueOf: (entry) => entry.task,
    ),
    RawDataGridColumn.number(
      id: 'hours',
      label: 'Hours',
      width: 100,
      valueOf: (entry) => entry.hours,
      withValue: (entry, hours) =>
          (id: entry.id, task: entry.task, hours: hours),
    ),
  ];

  void hear(RawDataGridMessage message) {
    messages.add(message);
    unawaited(message.done?.then((_) => over.add(message.text)));
  }

  Future<void> pump(
    WidgetTester tester,
    RawDataGridController<_Entry> controller, {
    ValueChanged<int>? onLeftOut,
    ValueChanged<RawDataGridFetch>? onFetch,
    ValueChanged<List<RawDataGridRefusal<_Entry>>>? onRefused,
    Widget Function(BuildContext context, String text)? emptyBuilder,
  }) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return call.method == 'Clipboard.getData' ? {'text': copied} : null;
      },
    );
    await tester.pumpWidget(
      WidgetsApp(
        key: UniqueKey(),
        color: const Color(0xFF000000),
        onGenerateRoute: (settings) => PageRouteBuilder(
          pageBuilder: (context, _, _) => Center(
            child: SizedBox(
              width: 400,
              height: 300,
              child: RawDataGrid<_Entry>(
                controller: controller,
                rowExtent: 20,
                headingExtent: 30,
                headingBuilder: (context, heading) =>
                    Text(heading.column.label),
                cellBuilder: (context, cell) => Text(cell.text),
                onRowsChanged: controller.savesChanges ? null : (_) {},
                onMessage: hear,
                onLeftOut: onLeftOut,
                onFetch: onFetch,
                onRefused: onRefused,
                emptyBuilder: emptyBuilder,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  RawDataGridController<_Entry> rows(int count) => RawDataGridController(
    rowKey: (entry) => entry.id,
    rows: [for (var i = 0; i < count; i++) (id: i, task: 'Task $i', hours: i)],
    filter: (entry, query) => entry.task.contains(query),
    columns: columns(),
  );

  testWidgets('says how many values were left out', (tester) async {
    final controller = rows(3);
    addTearDown(controller.dispose);
    await pump(tester, controller);
    copied = 'four\n5';
    controller.selectCell(0, 'hours');
    await controller.paste();
    expect(messages.single.kind, RawDataGridMessageKind.warning);
    expect(messages.single.text, "1 value didn't fit");
    expect(messages.single.actionLabel, isNull);

    final left = <int>[];
    await pump(tester, controller, onLeftOut: left.add);
    await controller.paste();
    expect(left, [1]);
    expect(messages, hasLength(1), reason: 'the app says it in its own words');
  });

  group('rows that are loaded to be copied', () {
    late Completer<void>? waits;
    late bool fails;
    late RawDataGridController<_Entry> controller;

    setUp(() {
      waits = null;
      fails = false;
      controller = RawDataGridController.lazy(
        rowKey: (entry) => entry.id,
        load: (request) async {
          await waits?.future;
          if (fails) throw StateError('offline');
          return RawDataGridResponse(
            rows: [
              for (
                var i = request.first;
                i < request.first + request.count && i < 900;
                i++
              )
                (id: i, task: 'Task $i', hours: i),
            ],
            rowCount: 900,
          );
        },
        columns: columns(),
      );
      addTearDown(controller.dispose);
    });

    Future<void> copyAll(WidgetTester tester) async {
      await tester.tap(find.text('Task 1'));
      await tester.pump();
      waits = Completer();
      controller
        ..selectCell(0, 'task')
        ..selectCell(899, 'hours', extend: true);
      unawaited(controller.copy());
      await tester.pump(const Duration(milliseconds: 150));
    }

    testWidgets('are on their way, and then copied', (tester) async {
      await pump(tester, controller);
      await copyAll(tester);
      expect(messages.single.kind, RawDataGridMessageKind.loading);
      expect(messages.single.text, 'Loading: 900 rows');
      expect(over, isEmpty);
      waits!.complete();
      waits = null;
      await tester.pumpAndSettle();
      expect(messages.last.kind, RawDataGridMessageKind.success);
      expect(messages.last.text, 'Copied');
      expect(messages, hasLength(2));
      expect(over, ['Loading: 900 rows']);
    });

    testWidgets('could not be loaded, and can once more', (tester) async {
      await pump(tester, controller);
      await copyAll(tester);
      fails = true;
      waits!.complete();
      waits = null;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);
      expect(messages.last.kind, RawDataGridMessageKind.error);
      expect(messages.last.actionLabel, 'Try again');
      fails = false;
      messages.last.onAction!();
      await tester.pumpAndSettle();
      expect(copied, contains('Task 899'));
    });

    testWidgets('end their message with the grid', (tester) async {
      await pump(tester, controller);
      await copyAll(tester);
      await tester.pumpWidget(const SizedBox());
      waits!.complete();
      waits = null;
      await tester.pumpAndSettle();
      expect(messages, hasLength(1));
      expect(over, ['Loading: 900 rows']);
    });

    testWidgets('are for onFetch where the app has one', (tester) async {
      final fetches = <RawDataGridFetch>[];
      await pump(tester, controller, onFetch: fetches.add);
      await copyAll(tester);
      waits!.complete();
      waits = null;
      await tester.pumpAndSettle();
      expect(fetches, hasLength(1));
      expect(messages, isEmpty);
    });
  });

  group('a change that is not saved', () {
    late Map<Object, String>? refused;
    late RawDataGridController<_Entry> controller;

    setUp(() {
      refused = {0: 'At most 12 hours'};
      controller = RawDataGridController.lazy(
        rowKey: (entry) => entry.id,
        load: (request) async => RawDataGridResponse(
          rows: [
            for (var i = 0; i < 5; i++) (id: i, task: 'Task $i', hours: 1),
          ],
          rowCount: 5,
        ),
        save: (changes) async => switch (refused) {
          final refused? => RawDataGridSaved(refused: refused),
          null => throw StateError('offline'),
        },
        columns: columns(),
      );
      addTearDown(controller.dispose);
    });

    Future<void> type(WidgetTester tester, String hours) async {
      copied = hours;
      controller.selectCell(0, 'hours');
      await controller.paste();
      await tester.pumpAndSettle();
    }

    testWidgets('says why, until it is mended', (tester) async {
      await pump(tester, controller);
      await type(tester, '20');
      final message = messages.single;
      expect(message.kind, RawDataGridMessageKind.error);
      expect(message.text, 'Not saved: At most 12 hours');
      expect(message.actionLabel, 'Edit');
      message.onAction!();
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsOneWidget);
      expect(over, isEmpty);
      refused = const {};
      await tester.enterText(find.byType(EditableText), '8');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(over, [message.text]);
    });

    testWidgets('can be tried again without a connection', (tester) async {
      await pump(tester, controller);
      refused = null;
      await type(tester, '9');
      expect(tester.takeException(), isStateError);
      expect(messages.single.text, 'Not saved');
      expect(messages.single.actionLabel, 'Try again');
      refused = const {};
      messages.single.onAction!();
      await tester.pumpAndSettle();
      expect(over, ['Not saved']);
    });

    testWidgets('is for onRefused where the app has one', (tester) async {
      final refusals = <RawDataGridRefusal<_Entry>>[];
      await pump(tester, controller, onRefused: refusals.addAll);
      await type(tester, '20');
      expect(refusals.single.errorText, 'At most 12 hours');
      expect(messages, isEmpty);
    });
  });

  testWidgets('says under the headings why there are no rows', (tester) async {
    final controller = rows(3);
    addTearDown(controller.dispose);
    Widget empty(BuildContext context, String text) =>
        SizedBox.expand(key: const Key('empty'), child: Text('<$text>'));
    await pump(tester, controller, emptyBuilder: empty);
    expect(find.byKey(const Key('empty')), findsNothing);

    controller.query = 'nowhere';
    await tester.pumpAndSettle();
    expect(find.text('<No results>'), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('empty'))),
      const Rect.fromLTWH(200, 180, 400, 270),
    );

    controller
      ..query = ''
      ..rows = const [];
    await tester.pumpAndSettle();
    expect(find.text('<No rows>'), findsOneWidget);
  });

  testWidgets('says that a server found nothing', (tester) async {
    final controller = RawDataGridController<_Entry>.lazy(
      rowKey: (entry) => entry.id,
      load: (request) async => RawDataGridResponse(
        rows: [if (request.query.isEmpty) (id: 1, task: 'Task', hours: 1)],
        rowCount: request.query.isEmpty ? 1 : 0,
      ),
      columns: columns(),
    );
    addTearDown(controller.dispose);
    await pump(tester, controller, emptyBuilder: (context, text) => Text(text));
    expect(find.text('No results'), findsNothing);
    controller.query = 'nowhere';
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
  });
}
