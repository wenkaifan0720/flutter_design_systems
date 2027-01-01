import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

typedef _Entry = ({String task, double hours, bool isBilled});

void main() {
  late RawDataGridController<_Entry> entries;
  var layout = const RawTableLayout();

  setUp(() {
    layout = const RawTableLayout();
    entries = RawDataGridController(
      rows: [
        for (var i = 0; i < 1000; i++)
          (task: 'Task $i', hours: i % 8 + .5, isBilled: i.isEven),
      ],
      columns: [
        RawDataGridColumn.text(
          id: 'task',
          label: 'Task',
          width: 140,
          pinned: RawDataGridPin.start,
          valueOf: (entry) => entry.task,
        ),
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          width: 100,
          valueOf: (entry) => entry.hours,
        ),
        RawDataGridColumn.yesNo(
          id: 'billed',
          label: 'Billed',
          width: 100,
          valueOf: (entry) => entry.isBilled,
        ),
      ],
    );
    addTearDown(entries.dispose);
  });

  Future<void> show(
    WidgetTester t, {
    double width = 600,
    double scale = 1,
    TextDirection way = TextDirection.ltr,
    Widget? Function(BuildContext, RawDataGridCell<_Entry>)? cellBuilder,
  }) => t.pumpWidget(
    MinimalApp(
      light: MinimalThemeData.standard(Brightness.light),
      dark: MinimalThemeData.standard(Brightness.dark),
      brightness: Brightness.light,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: way,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                height: 400,
                child: StatefulBuilder(
                  builder: (context, set) => MinimalDataGrid<_Entry>(
                    controller: entries,
                    semanticLabel: 'Time entries',
                    layout: layout,
                    onLayoutChanged: (now) => set(() => layout = now),
                    cellBuilder: cellBuilder,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('rows on their way are grey bars, and what failed can be tried '
      'again', (t) async {
    var fails = false;
    entries = RawDataGridController.lazy(
      rowKey: (entry) => entry.task,
      load: (request) async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (fails) throw Exception('502');
        return RawDataGridResponse(
          rows: [
            for (var i = request.first; i < request.first + request.count; i++)
              (task: 'Task $i', hours: i % 8 + .5, isBilled: i.isEven),
          ],
          rowCount: 5000,
        );
      },
      columns: entries.columns,
    );
    addTearDown(entries.dispose);
    final bars = find.byType(FractionallySizedBox);
    await show(t);
    await t.pump(const Duration(milliseconds: 50));
    expect(bars, findsNothing);
    await t.pump(const Duration(milliseconds: 100));
    expect(bars, findsAtLeast(20));
    await t.pump(const Duration(milliseconds: 300));
    expect(bars, findsNothing);
    expect(find.text('Task 3'), findsOneWidget);
    fails = true;
    entries.query = 'x';
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(bars, findsNothing);
    expect(find.text("Couldn't load results"), findsOneWidget);
    expect(find.textContaining('502'), findsNothing);
    fails = false;
    await t.tap(find.text('Try again'));
    await t.pump(const Duration(milliseconds: 450));
    await t.pump();
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Task 3'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('a group of a server says how many rows it has before these '
      'are loaded', (t) async {
    entries = RawDataGridController.lazy(
      rowKey: (entry) => entry.task,
      groupBy: const ['billed'],
      load: (request) async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        return request.groupColumn == null
            ? const RawDataGridResponse(
                rows: [(task: 'Task', hours: 2.5, isBilled: false)],
                rowCount: 1,
              )
            : const RawDataGridResponse.groups([
                RawDataGridGroup(true, label: 'Billed in May', rowCount: 1250),
                RawDataGridGroup(false, label: 'Open', rowCount: 1),
              ]);
      },
      columns: entries.columns,
    );
    addTearDown(entries.dispose);
    await show(t);
    await t.pump(const Duration(milliseconds: 450));
    await t.pump();
    expect(find.textContaining('1,250', findRichText: true), findsOneWidget);
    await t.tap(find.textContaining('Open', findRichText: true));
    await t.pump(const Duration(milliseconds: 150));
    expect(find.byType(FractionallySizedBox), findsNWidgets(3));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump();
    expect(find.text('Task'), findsOneWidget);
    expect(find.byType(FractionallySizedBox), findsNothing);
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('copying rows that are not loaded says how it goes', (t) async {
    final copied = <String>[];
    var isLate = false, fails = false;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          if (isLate) throw PlatformException(code: 'copy_fail');
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    entries = RawDataGridController.lazy(
      rowKey: (entry) => entry.task,
      load: (request) async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (fails) throw Exception('502');
        return RawDataGridResponse(
          rows: [
            for (var i = request.first; i < request.first + request.count; i++)
              (task: 'Task $i', hours: i % 8 + .5, isBilled: i.isEven),
          ],
          rowCount: 50000,
        );
      },
      columns: entries.columns,
    );
    addTearDown(entries.dispose);
    await show(t);
    await t.pump(const Duration(milliseconds: 500));
    Future<void> copy(int last) async {
      entries
        ..selectCell(0, 'task')
        ..selectCell(last, 'task', extend: true);
      unawaited(entries.copy());
      await t.pump(const Duration(milliseconds: 150));
      await t.pump(const Duration(milliseconds: 250));
    }

    await copy(2499);
    expect(find.text('Loading: 2,500 rows'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 1));
    expect(copied.single.split('\n'), hasLength(2500));
    expect(find.text('Copied'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 1));

    fails = true;
    await copy(2999);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text("Couldn't load results"), findsOneWidget);
    fails = false;
    isLate = true;
    await t.tap(find.text('Try again'));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('3,000 rows'), findsOneWidget);
    expect(copied, hasLength(1));
    isLate = false;
    await t.tap(find.text('Copy'));
    await t.pump(const Duration(seconds: 1));
    expect(copied.last.split('\n'), hasLength(3000));
    await t.pumpAndSettle(const Duration(seconds: 1));

    await copy(40000);
    expect(find.text('At most 10,000 rows at once'), findsOneWidget);
    expect(copied, hasLength(2));
    await t.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('a change that is refused is marked, with a way to mend it', (
    t,
  ) async {
    final saves =
        <
          Completer<
            RawDataGridSaved<({String task, double hours, bool isBilled})>
          >
        >[];
    final rows = [
      for (var i = 0; i < 40; i++)
        (task: 'Task $i', hours: i % 8 + .5, isBilled: i.isEven),
    ];
    entries = RawDataGridController.lazy(
      rowKey: (entry) => entry.task,
      load: (request) => RawDataGridResponse(
        rows: rows.skip(request.first).take(request.count).toList(),
        rowCount: rows.length,
      ),
      save: (changes) {
        saves.add(Completer());
        return saves.last.future;
      },
      columns: [
        entries.columns.first,
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          width: 100,
          valueOf: (entry) => entry.hours,
          withValue: (entry, hours) => (
            task: entry.task,
            hours: (hours ?? 0).toDouble(),
            isBilled: entry.isBilled,
          ),
        ),
      ],
    );
    addTearDown(entries.dispose);
    await show(t);
    await t.pump();
    Future<void> type(int row, String text) async {
      entries
        ..selectCell(row, 'hours')
        ..edit();
      await t.pump();
      await t.pump();
      t.testTextInput.enterText(text);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
    }

    await type(1, '30');
    expect(find.text('30'), findsOneWidget);
    saves[0].complete(
      const RawDataGridSaved(refused: {'Task 1': 'At most 24'}),
    );
    await t.pumpAndSettle();
    expect(find.text('30'), findsNothing);
    expect(find.text('Not saved: At most 24'), findsOneWidget);
    expect(find.byType(MinimalTooltip), findsOneWidget);
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    expect(
      t.widget<EditableText>(find.byType(EditableText)).controller.text,
      '30',
    );
    expect(find.text('At most 24'), findsOneWidget);
    t.testTextInput.enterText('3');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    // The message about it goes.
    await t.pumpAndSettle();
    expect(find.text('Not saved: At most 24'), findsNothing);
    saves[1].completeError(Exception('offline'));
    await t.pumpAndSettle();
    expect(find.text('Not saved'), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(entries.rowAt(1)!.hours, 3);
    saves[2].complete(const RawDataGridSaved());
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(MinimalTooltip), findsNothing);
    expect(entries.rowAt(1)!.hours, 3);
  });

  testWidgets('a yes is a check mark, which a screen reader reads', (t) async {
    await show(t);
    await t.pumpAndSettle();
    expect(find.text('Yes'), findsNothing);
    expect(find.bySemanticsLabel('Yes'), findsWidgets);
    expect(find.bySemanticsLabel('No'), findsWidgets);
  });

  testWidgets('a cell of your own stands in place of the text', (t) async {
    await show(
      t,
      cellBuilder: (context, cell) => cell.column.id == 'task'
          ? MinimalStatusBadge(Text('${cell.index}!'))
          : null,
    );
    expect(find.text('3!'), findsOneWidget);
    expect(find.text('Task 3'), findsNothing);
    expect(find.text('3.5'), findsWidgets);
  });

  testWidgets('a right click on a cell copies', (t) async {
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
    await t.tapAt(
      t.getCenter(find.text('Task 2')),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Copy'));
    await t.pumpAndSettle();
    expect(copied, ['Task 2']);
  });

  testWidgets('a right click on a heading hides its column, and shows all '
      'again', (t) async {
    await show(t);
    Future<void> open(String heading) async {
      await t.tapAt(
        t.getCenter(find.text(heading)),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
    }

    await open('HOURS');
    expect(find.text('Copy'), findsNothing);
    await t.tap(find.textContaining('Hide'));
    await t.pumpAndSettle();
    expect(find.text('HOURS'), findsNothing);
    await open('BILLED');
    await t.tap(find.textContaining('Show'));
    await t.pumpAndSettle();
    expect(find.text('HOURS'), findsOneWidget);
  });

  testWidgets('Tab comes to it once, and it says so when nothing is there', (
    t,
  ) async {
    await show(t);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(entries.range.value?.column, 'task');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(entries.range.value?.column, 'hours');
    entries.rows = const [];
    await t.pumpAndSettle();
    expect(find.text('Task 0'), findsNothing);
    expect(
      find.text(MinimalLocalizations.of(t.element(find.text('TASK'))).noRows),
      findsOneWidget,
    );
  });

  for (final way in TextDirection.values) {
    testWidgets('at double text size the rows are higher and no number is '
        'cut ($way)', (t) async {
      await show(t);
      final before =
          t.getTopLeft(find.text('Task 2')).dy -
          t.getTopLeft(find.text('Task 1')).dy;
      await show(t, scale: 2, way: way);
      final after =
          t.getTopLeft(find.text('Task 2')).dy -
          t.getTopLeft(find.text('Task 1')).dy;
      expect(after, greaterThan(before * 1.25));
      for (final text in ['Task 2', '2.5']) {
        final words = t.renderObject<RenderParagraph>(find.text(text));
        expect(words.didExceedMaxLines, isFalse, reason: text);
        expect(words.size.height, lessThan(after), reason: text);
      }
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a finger has grips to pull, and rows as high as it needs', (
    t,
  ) async {
    await show(t);
    final row =
        t.getTopLeft(find.text('Task 2')).dy -
        t.getTopLeft(find.text('Task 1')).dy;
    expect(row, greaterThanOrEqualTo(40));
    final wide = t.getTopLeft(find.text('BILLED')).dx;
    final heading = t.getRect(find.text('BILLED'));
    await t.dragFrom(
      Offset(heading.left - 20, heading.center.dy),
      const Offset(40, 0),
    );
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('BILLED')).dx, closeTo(wide + 40, 2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  group('changing', () {
    late List<List<RawDataGridChange<_Entry>>> calls;

    Future<void> change(WidgetTester t, {double height = 400}) {
      calls = [];
      entries = RawDataGridController(
        rows: [
          for (var i = 0; i < 1000; i++)
            (task: 'Task $i', hours: i + .5, isBilled: i.isEven),
        ],
        rowKey: (entry) => int.parse(entry.task.split(' ')[1]),
        columns: [
          RawDataGridColumn.text(
            id: 'task',
            label: 'Task',
            width: 140,
            valueOf: (entry) => entry.task,
            withValue: (entry, task) =>
                (task: task, hours: entry.hours, isBilled: entry.isBilled),
          ),
          RawDataGridColumn.number(
            id: 'hours',
            label: 'Hours',
            width: 100,
            valueOf: (entry) => entry.hours,
            withValue: (entry, hours) => (
              task: entry.task,
              hours: hours?.toDouble() ?? 0,
              isBilled: entry.isBilled,
            ),
          ),
          RawDataGridColumn.yesNo(
            id: 'billed',
            label: 'Billed',
            width: 100,
            valueOf: (entry) => entry.isBilled,
            withValue: (entry, isBilled) =>
                (task: entry.task, hours: entry.hours, isBilled: isBilled),
          ),
        ],
      );
      addTearDown(entries.dispose);
      return t.pumpWidget(
        MinimalApp(
          light: MinimalThemeData.standard(Brightness.light),
          dark: MinimalThemeData.standard(Brightness.dark),
          brightness: Brightness.light,
          home: MinimalHost(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                height: height,
                child: MinimalDataGrid<_Entry>(
                  controller: entries,
                  semanticLabel: 'Time entries',
                  onRowsChanged: (changes) {
                    calls.add(changes);
                    final now = {
                      for (final change in changes) change.before: change.after,
                    };
                    entries.rows = [
                      for (final entry in entries.rows) now[entry] ?? entry,
                    ];
                  },
                ),
              ),
            ),
          ),
        ),
      );
    }

    Future<void> press(WidgetTester t, String text) async {
      await t.tapAt(
        t.getCenter(find.text(text)),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
    }

    testWidgets('the words stay where they are as a cell is opened', (t) async {
      await change(t);
      for (final text in ['Task 2', '2.5']) {
        await press(t, text);
        final words = t.renderObject<RenderParagraph>(find.text(text)),
            all = TextSelection(baseOffset: 0, extentOffset: text.length);
        final before = words.localToGlobal(
          words.getBoxesForSelection(all).first.toRect().topLeft,
        );
        await t.sendKeyEvent(LogicalKeyboardKey.f2);
        await t.pump();
        final field = t.renderObject<RenderEditable>(
          find.descendant(
            of: find.byType(MinimalDataGrid<_Entry>),
            matching: find.byElementPredicate(
              (e) => e.renderObject is RenderEditable,
            ),
          ),
        );
        final at = field.localToGlobal(
          field.getBoxesForSelection(all).first.toRect().topLeft,
        );
        expect(at.dx, closeTo(before.dx, .1), reason: text);
        expect(at.dy, closeTo(before.dy, .1), reason: text);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pump();
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a wrong value says so under it, also in the last row', (
      t,
    ) async {
      await change(t);
      await press(t, '2.5');
      t.testTextInput.enterText('many');
      await t.pump();
      final height = t.getSize(find.byType(EditableText)).height;
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      final wrong = t.getRect(find.text("Can't read this number"));
      expect(wrong.top, greaterThan(t.getRect(find.byType(EditableText)).top));
      expect(t.getSize(find.byType(EditableText)).height, height);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pump();
      entries.selectCell(999, 'hours');
      entries.edit();
      await t.pump();
      t.testTextInput.enterText('many');
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(
        t.getRect(find.text("Can't read this number")).bottom,
        lessThanOrEqualTo(400),
      );
      expect(t.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a checkbox turns over, and takes no keyboard', (t) async {
      await change(t);
      final box = find.byType(MinimalCheckbox).at(1);
      await t.tap(box, kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(calls.single.single.after.isBilled, isTrue);
      expect(entries.range.value?.row, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pump();
      expect(calls.last.single.after.isBilled, isFalse);
      await t.pumpAndSettle();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a checkbox has a name, and is one thing for a screen reader', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await change(t);
      expect(
        t.getSemantics(find.byType(MinimalCheckbox).at(1)),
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
      semantics.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a right click cuts, pastes and empties, and says what '
        "didn't fit", (t) async {
      String? copied;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return call.method == 'Clipboard.getData' ? {'text': copied} : null;
        },
      );
      await change(t);
      Future<void> choose(String text, String item) async {
        await t.tapAt(
          t.getCenter(find.text(text)),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await t.pumpAndSettle();
        await t.tap(find.text(item));
        await t.pumpAndSettle();
      }

      await choose('2.5', 'Cut');
      expect(copied, '2.5');
      expect(calls.single.single.after.hours, 0);
      await choose('3.5', 'Paste');
      expect(calls.last.single.after.hours, 2.5);
      await choose('4.5', 'Clear');
      expect(calls.last.single.after.hours, 0);
      copied = 'many';
      await choose('5.5', 'Paste');
      expect(find.text("1 value didn't fit"), findsOneWidget);
      await t.pumpAndSettle(const Duration(seconds: 10));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  group('groups and trees', () {
    late RawDataGridController<_Work> works;

    Future<void> see(
      WidgetTester t,
      RawDataGridController<_Work> controller, {
      double width = 600,
      double scale = 1,
      TextDirection way = TextDirection.ltr,
    }) {
      works = controller;
      addTearDown(works.dispose);
      return t.pumpWidget(
        MinimalApp(
          light: MinimalThemeData.standard(Brightness.light),
          dark: MinimalThemeData.standard(Brightness.dark),
          brightness: Brightness.light,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Directionality(
                textDirection: way,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    height: 400,
                    child: MinimalDataGrid<_Work>(
                      controller: works,
                      semanticLabel: 'Work',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    List<RawDataGridColumn<_Work>> columns({
      bool narrow = false,
      bool isPinned = false,
    }) => [
      RawDataGridColumn.text(
        id: 'name',
        label: 'Name',
        width: narrow ? 100 : 200,
        pinned: isPinned ? RawDataGridPin.start : null,
        valueOf: (work) => work.name,
      ),
      RawDataGridColumn.text(
        id: 'client',
        label: 'Client',
        width: narrow ? 80 : 160,
        valueOf: (work) => work.client,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 100,
        hasTotal: true,
        valueOf: (work) => work.hours,
      ),
    ];

    RawDataGridController<_Work> byClient({bool narrow = false}) =>
        RawDataGridController(
          rows: const [
            _Work('Map', 'Harbour Museum', 1200000),
            _Work('Signs', 'Harbour Museum', 34567.5),
            _Work('Menu', 'Nord', 3),
          ],
          groupBy: const ['client'],
          columns: columns(narrow: narrow),
        );

    RawDataGridController<_Work> tree() => RawDataGridController.tree(
      roots: const [
        _Work('Museum', '', 9, [
          _Work('Maps', '', 9, [_Work('Print', '', 9)]),
        ]),
        _Work('Nord', '', 3),
      ],
      childrenOf: (work) => work.parts,
      columns: columns(),
    );

    // The colours down the pinned column, beside the names.
    Future<List<int>> colorsDown(
      WidgetTester t,
      double top,
      double bottom,
    ) async {
      final image = (await t.runAsync(
        () => captureImage(t.element(find.byType(MinimalDataGrid<_Work>))),
      ))!;
      final pixels = (await t.runAsync(image.toByteData))!;
      final width = image.width;
      image.dispose();
      return [
        for (var y = top.round(); y < bottom; y++)
          pixels.getUint32((y * width + 180) * 4),
      ];
    }

    int lines(List<int> colors) => colors
        .where((color) => color != colors.first && color != colors.last)
        .length;

    RawDataGridController<_Work> pinned(int count) => RawDataGridController(
      rows: [for (var i = 0; i < count; i++) _Work('Work $i', 'Nord', 1)],
      columns: columns(isPinned: true),
    );

    testWidgets('one line lies between the last row and the totals', (t) async {
      t.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await see(t, pinned(3));
      double at(String text) => t.getCenter(find.text(text)).dy;
      final usual = lines(await colorsDown(t, at('Work 1'), at('Work 2')));
      expect(usual, greaterThan(0));
      expect(
        lines(await colorsDown(t, at('Work 2'), at('Total'))),
        lessThanOrEqualTo(usual),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a line lies over the totals where a row is cut off', (
      t,
    ) async {
      t.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await see(t, pinned(1000));
      double at(String text) => t.getCenter(find.text(text)).dy;
      final row = at('Work 2') - at('Work 1'), total = at('Total');
      expect(lines(await colorsDown(t, total - row * .7, total)), isPositive);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a press anywhere on a group closes it', (t) async {
      await see(t, byClient());
      expect(find.text('Map'), findsOneWidget);
      final name = find.text('Harbour Museum').first;
      await t.tap(name, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(find.text('Map'), findsNothing);
      expect(find.text('Menu'), findsOneWidget);
      await t.tapAt(
        t.getTopLeft(name) + const Offset(-20, 8),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(find.text('Map'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    for (final way in TextDirection.values) {
      testWidgets('at double text size a sum stays whole in its column '
          '($way)', (t) async {
        await see(t, byClient(narrow: true), scale: 2, way: way);
        for (final sum in ['1,234,567.5', '1,234,570.5']) {
          final text = find.text(sum);
          expect(text, findsOneWidget);
          expect(
            t.renderObject<RenderParagraph>(text).didExceedMaxLines,
            isFalse,
          );
          final at = t.getRect(text);
          expect(at.width, lessThanOrEqualTo(200));
          expect(at.left, greaterThanOrEqualTo(0));
          expect(at.right, lessThanOrEqualTo(600));
        }
        final name = find.text('Nord').first;
        expect(
          t.renderObject<RenderParagraph>(name).didExceedMaxLines,
          isFalse,
        );
        final total = t.getRect(find.text('Total'));
        expect(
          way == TextDirection.ltr ? total.left : 600 - total.right,
          lessThan(20),
        );
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('the arrow of a tree turns, and its rows stand further in', (
      t,
    ) async {
      await see(t, tree());
      final museum = t.getTopLeft(find.text('Museum')).dx;
      expect(t.getTopLeft(find.text('Nord')).dx, museum);
      double turn() => t
          .widget<RotationTransition>(find.byType(RotationTransition).first)
          .turns
          .value;
      expect(turn(), 0);
      await t.tapAt(t.getTopLeft(find.text('Museum')) + const Offset(-16, 8));
      await t.pumpAndSettle();
      expect(turn(), .25);
      expect(t.getTopLeft(find.text('Maps')).dx, museum + 16);
      expect(find.text('Print'), findsNothing);
    });

    testWidgets('a finger has room on the arrow', (t) async {
      await see(t, tree());
      final name = t.getRect(find.text('Museum'));
      for (final x in [2.0, name.left - 2]) {
        final shown = find.text('Maps').evaluate().isNotEmpty;
        await t.tapAt(Offset(x, name.center.dy));
        await t.pumpAndSettle();
        expect(find.text('Maps'), shown ? findsNothing : findsOneWidget);
      }
      expect(name.left, greaterThanOrEqualTo(40));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });
}

@immutable
class _Work {
  const _Work(this.name, this.client, this.hours, [this.parts = const []]);

  final String name, client;
  final num hours;
  final List<_Work> parts;
}
