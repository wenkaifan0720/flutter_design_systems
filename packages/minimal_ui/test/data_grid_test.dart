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
        expect(at.dx, closeTo(before.dx, 1.6), reason: text);
        expect(at.dy, closeTo(before.dy, 1), reason: text);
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
}
