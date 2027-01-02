import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  List<RawDataGridColumn<int>> columns({bool totals = false}) => [
    const RawDataGridColumn.selection(),
    RawDataGridColumn.text(
      id: 'name',
      label: 'Name',
      valueOf: (row) => 'Row $row',
    ),
    RawDataGridColumn.number(
      id: 'hours',
      label: 'Hours',
      hasTotal: totals,
      valueOf: (row) => row,
    ),
  ];

  Future<void> showGrid(
    WidgetTester t,
    RawDataGridController<int> controller, {
    RawTableLayout layout = const RawTableLayout(),
    void Function(BuildContext, String)? onChooseColumns,
  }) async {
    addTearDown(controller.dispose);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (context, _) => FocusScope(
          autofocus: true,
          child: StatefulBuilder(
            builder: (context, set) => RawDataGrid<int>(
              controller: controller,
              rowExtent: 32,
              layout: layout,
              onLayoutChanged: onChooseColumns == null
                  ? null
                  : (now) => set(() => layout = now),
              onChooseColumns: onChooseColumns,
              headingBuilder: (context, heading) =>
                  Text(heading.column.label, key: ValueKey(heading.column.id)),
              cellBuilder: (context, cell) => Text(cell.text),
            ),
          ),
        ),
      ),
    );
    await t.pump();
  }

  testWidgets('the column menu leaves a name beside the check boxes', (
    t,
  ) async {
    late List<RawTableColumnChoice> choices;
    await showGrid(
      t,
      RawDataGridController(rows: const [1], columns: columns()),
      onChooseColumns: (heading, _) =>
          choices = RawTableColumns.choicesOf(heading),
    );
    Future<void> menu(String label) async {
      await t.tap(
        find.text(label),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await t.pump();
    }

    await menu('Hours');
    choices.last.onPressed!();
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    expect(find.text('Hours'), findsNothing);
    await menu('Name');
    expect(choices.first.onPressed, isNull);
  });

  testWidgets('a saved layout cannot leave just the check boxes', (t) async {
    await showGrid(
      t,
      RawDataGridController(rows: const [1], columns: columns()),
      layout: const RawTableLayout(shown: {'name': false, 'hours': false}),
    );
    expect(find.text('Row 1'), findsOneWidget);
  });

  testWidgets('copying the grid keeps the group name and Total', (t) async {
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    await showGrid(
      t,
      RawDataGridController(
        rows: const [2],
        groupBy: const ['name'],
        columns: columns(totals: true),
      ),
    );
    await t.tap(find.text('Row 2').last);
    await t.pump();
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyA);
    await t.sendKeyEvent(LogicalKeyboardKey.keyC);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pump();
    expect(copied, 'Row 2\t2\nRow 2\t2\nTotal\t2');
  });

  final wednesday = DateTime(2026, 11, 18);
  RawCalendarController week() {
    final controller = RawCalendarController(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      unit: RawCalendarUnit.week,
      mode: RawCalendarMode.range,
      selectedRange: RawDateRange(wednesday, wednesday),
    );
    addTearDown(controller.dispose);
    return controller;
  }

  testWidgets('a range selects the whole week before the calendar opens', (
    t,
  ) async {
    final controller = week();
    await t.pumpWidget(
      Column(
        children: [
          for (var day = 15; day <= 23; day++)
            if (controller.isSelected(DateTime(2026, 11, day)))
              Text('$day', textDirection: TextDirection.ltr),
        ],
      ),
    );
    expect(t.widgetList<Text>(find.byType(Text)).map((text) => text.data), [
      '16',
      '17',
      '18',
      '19',
      '20',
      '21',
      '22',
    ]);
  });

  testWidgets('a title follows the start of the week in the calendar', (
    t,
  ) async {
    final controller = week();
    final title = ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final range = controller.selectedRange!;
        return Text('From ${range.start.day} to ${range.end!.day}');
      },
    );
    Future<String?> show(Locale locale, {int? firstWeekday}) async {
      await t.pumpWidget(
        Localizations(
          locale: locale,
          delegates: const [
            RawWidgetsLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: Column(
            children: [
              title,
              RawCalendarDatePicker(
                controller: controller,
                firstWeekday: firstWeekday,
                dayBuilder: (context, day, states) => Text(day.label),
              ),
            ],
          ),
        ),
      );
      await t.pump();
      return t.widget<Text>(find.textContaining('From ')).data;
    }

    expect(
      [
        await show(const Locale('en')),
        await show(const Locale('de')),
        await show(const Locale('de'), firstWeekday: DateTime.saturday),
      ],
      ['From 15 to 21', 'From 16 to 22', 'From 14 to 20'],
    );
  });

  for (final locale in const [
    Locale('ja'),
    Locale('zh'),
    Locale('zh', 'TW'),
    Locale('ko'),
  ]) {
    testWidgets('day and week ranges begin with the year in $locale', (
      t,
    ) async {
      final words = RawPeriodWords.forLocale(locale);
      final days = RawDateRange(DateTime(2026, 11, 16), DateTime(2026, 11, 22));
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Text(words.rangeLabel(days)),
              Text(
                words.dateLabel(
                  wednesday,
                  unit: RawCalendarUnit.week,
                  firstWeekday: DateTime.monday,
                ),
              ),
            ],
          ),
        ),
      );
      final label = locale.languageCode == 'ko'
          ? '2026년 11월 16일 – 11월 22일'
          : '2026年11月16日 – 11月22日';
      expect(t.widgetList<Text>(find.byType(Text)).map((text) => text.data), [
        label,
        label,
      ]);
    });
  }

  testWidgets(
    'Tab reaches a disabled Select all when the filter hides every row',
    (t) async {
      final controller = RawDataGridController<int>(
        rows: const [1],
        columns: columns(),
        filter: (row, query) => '$row' == query,
      );
      await showGrid(t, controller);
      controller.query = '2';
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      final all = t
          .getSemantics(find.byKey(const ValueKey('selection')))
          .getSemanticsData();
      expect(all.label, 'Select all');
      final flags = all.flagsCollection;
      expect(flags.isChecked, CheckedState.isFalse);
      expect(flags.isEnabled, Tristate.isFalse);
      expect(flags.isFocused, Tristate.isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(controller.sortColumn, 'name');
    },
  );

  for (final up in [false, true]) {
    testWidgets(
      up
          ? 'Shift keeps the start of a range checked upwards with Space'
          : 'Shift selects from the check box last pressed with Space',
      (t) async {
        final controller = RawDataGridController<int>(
          rows: const [0, 1, 2, 3, 4],
          columns: columns(),
        );
        await showGrid(t, controller);
        await t.tap(find.text(up ? 'Row 3' : 'Row 1'));
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await t.pump();
        if (up) {
          await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await t.pump();
        }
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pump();
        expect(controller.selectedRows, up ? [2, 3] : [1]);
        final y = t.getCenter(find.text(up ? 'Row 0' : 'Row 4')).dy;
        await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await t.tapAt(Offset(24, y), kind: PointerDeviceKind.mouse);
        await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await t.pump();
        expect(controller.selectedRows, up ? [0, 1, 2, 3] : [1, 2, 3, 4]);
      },
    );
  }
}
