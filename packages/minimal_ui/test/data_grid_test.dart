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
}
