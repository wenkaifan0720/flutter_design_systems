# Data grid: `MinimalDataGrid`

A data grid is a table of thousands of rows whose cells people can select and copy.

**Use it** for records people work through, such as the time entries of a year.

**Use instead:**

- [`MinimalDataTable`](data-table.md) for some dozens of rows, or for rows that open.
- [`MinimalTable`](table.md) for figures people only read.

## How it is made

`MinimalDataGrid<R>(…)`

- `required RawDataGridController<R> controller`: Holds the rows and the columns.
- `String? semanticLabel`: What a screen reader calls the grid.
- `RawTableLayout layout = const RawTableLayout()`: The widths and the order people chose, and the columns they hid, as `onLayoutChanged` gave them.
- `ValueChanged<RawTableLayout>? onLayoutChanged`: Called with the new layout when people have changed it.
- `Widget? Function(BuildContext, RawDataGridCell<R>)? cellBuilder`: Builds a cell in place of its text, such as a status badge; return null for a cell with its text.
- `FocusNode? focusNode`: The focus of the grid; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it comes, if nothing else has it.

## Its pieces

`RawDataGridCell<R>(…)`: What a cell of a `RawDataGrid` is drawn from.

- `required R row`: The row's data.
- `required int index`: The place of the row in the grid, from 0.
- `required RawDataGridColumn<R> column`: The column.
- `required String text`: What the cell says.
- `required Set<WidgetState> states`: The states: `WidgetState.hovered` while a mouse is over the row, `WidgetState.focused` in the cell with the keyboard, `WidgetState.selected` in a selected row and in each of several selected cells, `WidgetState.dragged` while the column is moved, when the cell lies over others, and `WidgetState.scrolledUnder` in the pinned column that others scroll away under, for a line between them.

`RawDataGridController<R>(…)`: Holds the rows of a `RawDataGrid`, and how they are filtered, sorted and selected.

- `required List<R> rows`: All rows, not filtered and not sorted.
- `required List<RawDataGridColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: What tells a row from the others; null takes the row itself.
- `bool Function(R, String)? filter`: Whether `query` matches a row; null keeps every row.
- `bool cycleToUnsorted = true`: Whether a third press on a heading ends the sorting.

`RawTableLayout(…)`: The widths and the order that people gave the columns of a table, and which of them they hid.

- `List<String> order = const []`: The ids of the columns in the order they show.
- `Map<String, double> widths = const {}`: The width of a column by its id.
- `double? room`: How much room the columns had when they got their `widths`.
- `Map<String, bool> shown = const {}`: The columns that people hid or showed, by their ids: false for one that is hidden, and true for one that started hidden (`RawTableColumn.startsHidden`) and isn't any more.

`RawTableLayout.fromJson(…)`: The layout that `toJson` wrote. Also takes `Map<String, Object?> json`. Without `order`, `widths`, `room`, `shown`.

## Copy hours into a spreadsheet

Here are 2,000 entries. Sort them by Hours, then drag the mouse over some cells, copy them with Ctrl+C (Command+C on a Mac) and paste them into a spreadsheet. With a finger, tap a cell, pull one of the two dots to take in more, and hold the cells for Copy. The task stays in view while the other columns scroll.

```dart
import 'package:minimal_ui/minimal_ui.dart';

typedef Entry = ({String task, String person, DateTime day, double hours});

class CopyHours extends StatefulWidget {
  const CopyHours({super.key});
  @override
  State<CopyHours> createState() => _CopyHoursState();
}

class _CopyHoursState extends State<CopyHours> {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];
  static const people = ['Sam Okafor', 'Inez Park', 'Leo Silva'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 2000; i++)
        (
          task: tasks[i % 3],
          person: people[i % 3],
          day: DateTime(2026, 12, 18 - i ~/ 9),
          hours: (i * 7 % 15 + 1) / 4,
        ),
    ],
    columns: [
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        width: 150,
        pinned: RawDataGridPin.start,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.date(
        id: 'day',
        label: 'Day',
        width: 130,
        valueOf: (entry) => entry.day,
      ),
      RawDataGridColumn.text(
        id: 'person',
        label: 'Person',
        minWidth: 130,
        valueOf: (entry) => entry.person,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 90,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
      ),
    ],
  );
  RawTableLayout layout = const RawTableLayout();

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620, maxHeight: 340),
    child: MinimalDataGrid(
      controller: entries,
      semanticLabel: 'Time entries',
      layout: layout,
      onLayoutChanged: (now) => setState(() => layout = now),
    ),
  );
}
```
