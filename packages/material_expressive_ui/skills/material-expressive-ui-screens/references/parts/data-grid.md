# Data grid: `ExpressiveDataGrid`

A data grid is a table of thousands of rows whose cells people can select, copy and change.

**Use it** for records people work through, such as the time entries of a year.

**Use instead:**

- [`ExpressiveDataTable`](data-table.md) for some dozens of rows, or for rows that open under themselves. In a grid, show the details of a row beside it or in a sheet.
- [`ExpressiveTable`](table.md) for figures people only read.

## How it is made

`ExpressiveDataGrid<R>(…)`

- `required RawDataGridController<R> controller`: Holds the rows and the columns.
- `String? semanticLabel`: What a screen reader calls the grid.
- `RawTableLayout layout = const RawTableLayout()`: The widths and the order people chose, and the columns they hid, as `onLayoutChanged` gave them.
- `ValueChanged<RawTableLayout>? onLayoutChanged`: Called with the new layout when people have changed it.
- `ValueChanged<List<RawDataGridChange<R>>>? onRowsChanged`: Called with the rows that people have changed, all at once for what they paste.
- `Widget? Function(BuildContext, RawDataGridCell<R>)? cellBuilder`: Builds a cell in place of its text, such as an `ExpressiveBadge`; return null for a cell with its text.
- `ExpressiveDensity? density`: How tight the rows are: 52 high, and 4 less with each step.
- `FocusNode? focusNode`: The focus of the grid; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it comes, if nothing else has it.

## Its pieces

`ExpressiveDensity(…)`: How tight the controls are.

- `double horizontal = 0`: The steps for widths.
- `double vertical = 0`: The steps for heights.

`RawDataGridCell<R>(…)`: What a cell of a `RawDataGrid` is drawn from.

- `required R row`: The row's data.
- `required int index`: The place of its line in the grid, from 0.
- `required RawDataGridColumn<R> column`: The column.
- `required String text`: What the cell says.
- `required Set<WidgetState> states`: The states: `WidgetState.hovered` while a mouse is over the row, `WidgetState.focused` in the cell with the keyboard, `WidgetState.selected` in a selected row and in each of several selected cells, `WidgetState.dragged` while the column is moved, when the cell lies over others, `WidgetState.scrolledUnder` in the pinned column that others scroll away under, for a line between them, and `WidgetState.error` with an `errorText`.
- `bool isRowSelected = false`: Whether its row is selected, as `RawDataGridController.toggle` does it.
- `String? errorText`: Why what people typed last isn't saved; null if nothing is wrong.
- `ValueChanged<Object?>? onChanged`: Puts another value into the cell, for a check box or a switch in it: a `bool` in a column with yes or no.
- `int? depth`: How deep the row stands in a `RawDataGridController.tree`, with 0 at the top.
- `bool isOpen = false`: Whether what the row holds is shown under it.
- `VoidCallback? onToggle`: Opens the row, or closes it, for an arrow before the `text`.

`RawDataGridChange<R>(…)`: A row that people have changed in a `RawDataGrid`.

- `required R before`: The row as it was.
- `required R after`: The row with the new values.

`RawDataGridController<R>(…)`: Holds the rows of a `RawDataGrid`, and how they are filtered, sorted, grouped and selected.

- `required List<R> rows`: All rows, not filtered and not sorted.
- `required List<RawDataGridColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: What tells a row from the others; null takes the row itself.
- `bool Function(R, String)? filter`: Whether `query` matches a row; null keeps every row.
- `bool cycleToUnsorted = true`: Whether a third press on a heading ends the sorting.
- `List<String> groupBy = const []`: The ids of the columns whose values make groups, such as the client and, in each group, the project.

`RawDataGridController<R>.tree(…)`: A grid of things that hold others, such as projects and their tasks: those at the top are `roots`, and `childrenOf` gives what is in one. Also takes `required List<R> roots`, `required Iterable<R> Function(R) childrenOf`. Without `rows`, `groupBy`.

`RawDataGridController<R>.lazy(…)`: A grid of rows that a server or a database has: `load` is called for some of them, `rowsPerLoad` at a time, as people come to them, sort or search. Also takes `required FutureOr<RawDataGridResponse<R>> Function(RawDataGridRequest<R>) load`, `FutureOr<RawDataGridSaved<R>> Function(List<RawDataGridChange<R>>)? save`, `int rowsPerLoad = 100`. Needs `rowKey`. Without `rows`, `filter`.

`RawTableLayout(…)`: The widths and the order that people gave the columns of a table, and which of them they hid.

- `List<String> order = const []`: The ids of the columns in the order they show.
- `Map<String, double> widths = const {}`: The width of a column by its id.
- `double? room`: How much room the columns had when they got their `widths`.
- `Map<String, bool> shown = const {}`: The columns that people hid or showed, by their ids: false for one that is hidden, and true for one that started hidden (`RawTableColumn.startsHidden`) and isn't any more.

`RawTableLayout.fromJson(…)`: The layout that `toJson` wrote. Also takes `Map<String, Object?> json`. Without `order`, `widths`, `room`, `shown`.

Used with it: [`ExpressiveFilledButton`](button.md), [`ExpressiveOutlinedButton`](buttons.md).

## Copy hours into a spreadsheet

Here are 2,000 entries. Sort them by Hours, then drag the mouse over some cells, copy them with Ctrl+C (Command+C on a Mac) and paste them into a spreadsheet. With a finger, tap a cell, pull one of the two dots to take in more, and hold the cells for Copy. The task stays in view while the other columns scroll.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        width: 96,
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
    child: ExpressiveDataGrid(
      controller: entries,
      semanticLabel: 'Time entries',
      layout: layout,
      onLayoutChanged: (now) => setState(() => layout = now),
    ),
  );
}
```

## Change the hours

Type over a cell, or open it with Enter, a double click or a second tap, and go on with Enter or Tab. Paste a column from your spreadsheet into Hours: the grid reads numbers, money and dates in the language of the app and says how many values didn't fit. Your app gets all rows that changed at once, so that one press of Undo takes them back.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Entry = ({int id, String task, double hours, bool isBilled});

class ChangeHours extends StatefulWidget {
  const ChangeHours({super.key});
  @override
  State<ChangeHours> createState() => _ChangeHoursState();
}

class _ChangeHoursState extends State<ChangeHours> {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 2000; i++)
        (
          id: i,
          task: tasks[i % 3],
          hours: (i * 7 % 15 + 1) / 4,
          isBilled: i % 4 == 0,
        ),
    ],
    rowKey: (entry) => entry.id,
    columns: [
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 150,
        valueOf: (entry) => entry.task,
        withValue: (entry, task) => (
          id: entry.id,
          task: task,
          hours: entry.hours,
          isBilled: entry.isBilled,
        ),
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 96,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
        withValue: (entry, hours) => hours != null && hours > 24
            ? throw const FormatException('24 hours at most')
            : (
                id: entry.id,
                task: entry.task,
                hours: hours?.toDouble() ?? 0,
                isBilled: entry.isBilled,
              ),
      ),
      RawDataGridColumn.yesNo(
        id: 'billed',
        label: 'Billed',
        width: 96,
        valueOf: (entry) => entry.isBilled,
        withValue: (entry, isBilled) => (
          id: entry.id,
          task: entry.task,
          hours: entry.hours,
          isBilled: isBilled,
        ),
      ),
    ],
  );
  final changed = <List<RawDataGridChange<Entry>>>[];

  void put(Iterable<Entry> rows) {
    final now = {for (final entry in rows) entry.id: entry};
    setState(
      () => entries.rows = [
        for (final entry in entries.rows) now[entry.id] ?? entry,
      ],
    );
  }

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: ExpressiveDataGrid(
            controller: entries,
            semanticLabel: 'Time entries',
            onRowsChanged: (changes) {
              changed.add(changes);
              put([for (final change in changes) change.after]);
            },
          ),
        ),
        ExpressiveOutlinedButton(
          onPressed: changed.isEmpty
              ? null
              : () => put([
                  for (final change in changed.removeLast()) change.before,
                ]),
          child: const Text('Undo'),
        ),
      ],
    ),
  );
}
```

## Select entries and bill them

A column of check boxes selects rows. Tick some, and the button bills them all. With Shift a click takes all rows from the last box, and the box in the heading selects every row of the grid.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Entry = ({int id, String task, double hours, bool isBilled});

class BillEntries extends StatefulWidget {
  const BillEntries({super.key});
  @override
  State<BillEntries> createState() => _BillEntriesState();
}

class _BillEntriesState extends State<BillEntries> {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 300; i++)
        (
          id: i,
          task: tasks[i % 3],
          hours: (i * 7 % 15 + 1) / 4,
          isBilled: false,
        ),
    ],
    rowKey: (entry) => entry.id,
    columns: [
      const RawDataGridColumn.selection(),
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 130,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 96,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
      ),
      RawDataGridColumn.yesNo(
        id: 'billed',
        label: 'Billed',
        width: 96,
        valueOf: (entry) => entry.isBilled,
      ),
    ],
  );

  void bill() {
    final chosen = entries.selectedKeys;
    entries
      ..rows = [
        for (final entry in entries.rows)
          (
            id: entry.id,
            task: entry.task,
            hours: entry.hours,
            isBilled: entry.isBilled || chosen.contains(entry.id),
          ),
      ]
      ..clearSelection();
  }

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: ExpressiveDataGrid(
            controller: entries,
            semanticLabel: 'Time entries',
          ),
        ),
        ListenableBuilder(
          listenable: entries,
          builder: (context, _) => ExpressiveFilledButton(
            onPressed: entries.selectedCount == 0 ? null : bill,
            child: Text('Bill ${entries.selectedCount} entries'),
          ),
        ),
      ],
    ),
  );
}
```

## Add up the hours of each client

Group the rows by one or more columns. Each group has its name, its number of rows and the totals of its columns, and the line at the foot has those of all rows. Press a group to close it. Then sort by Hours: the groups go by their totals, and the rows in each by their own hours.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Entry = ({String client, String task, double hours, int rate});

class AddUpHours extends StatefulWidget {
  const AddUpHours({super.key});
  @override
  State<AddUpHours> createState() => _AddUpHoursState();
}

class _AddUpHoursState extends State<AddUpHours> {
  static const clients = ['Harbour Museum', 'Café Almeida', 'City Library'];
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 600; i++)
        (
          client: clients[i * 5 % 7 % 3],
          task: tasks[i % 3],
          hours: (i * 7 % 15 + 1) / 4,
          rate: 80 + i % 4 * 5,
        ),
    ],
    groupBy: ['client'],
    columns: [
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 150,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.text(
        id: 'client',
        label: 'Client',
        width: 140,
        valueOf: (entry) => entry.client,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 100,
        fractionDigits: 2,
        hasTotal: true,
        valueOf: (entry) => entry.hours,
      ),
      RawDataGridColumn.money(
        id: 'amount',
        label: 'Amount',
        width: 130,
        hasTotal: true,
        valueOf: (entry) =>
            RawMoney((entry.hours * entry.rate * 100).round(), 'EUR'),
      ),
    ],
  );

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640, maxHeight: 340),
    child: ExpressiveDataGrid(
      controller: entries,
      semanticLabel: 'Hours of each client',
    ),
  );
}
```

## Open a project

A row can hold others, such as a project and its parts. Press the arrow to open it, or Enter in its first cell. People copy and change these rows like any others.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class Work {
  const Work(this.name, this.hours, [this.parts = const []]);

  final String name;
  final double hours;
  final List<Work> parts;
}

class OpenProjects extends StatefulWidget {
  const OpenProjects({super.key});
  @override
  State<OpenProjects> createState() => _OpenProjectsState();
}

class _OpenProjectsState extends State<OpenProjects> {
  final projects = RawDataGridController<Work>.tree(
    roots: const [
      Work('Harbour Museum', 41, [
        Work('Ship room', 26.5, [
          Work('Draw the map', 18),
          Work('Write captions', 8.5),
        ]),
        Work('Tickets', 14.5),
      ]),
      Work('Café Almeida', 12.25, [Work('Menu', 9), Work('Window', 3.25)]),
      Work('City Library', 7.5),
    ],
    childrenOf: (work) => work.parts,
    columns: [
      RawDataGridColumn.text(
        id: 'name',
        label: 'Project',
        minWidth: 200,
        valueOf: (work) => work.name,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 100,
        fractionDigits: 2,
        hasTotal: true,
        valueOf: (work) => work.hours,
      ),
    ],
  );

  @override
  void dispose() {
    projects.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
    child: ExpressiveDataGrid(controller: projects, semanticLabel: 'Projects'),
  );
}
```

## Load entries from a server

Here are 20,000 entries on a pretended server, which takes half a second to answer. Drag the scroll bar: grey bars stand for rows on their way, as high as the rows, so that nothing moves when they come. Sort by Hours, and the server sorts. Then type 13 into Hours: the server refuses it, the old value comes back, and a tooltip at the cell says why. Enter opens it again with the 13.

Your app writes `load`, which answers with some of the rows and how many there are, and `save`, if people may change them. The grid asks for the rows that people stop at and for those a screen further on. It uses no answer that comes after another sort or search, and shows a button to try again where `load` fails.

A column of check boxes selects the rows that are loaded, and has no box in its heading. For a choice such as "All 12,400 entries", put a button beside the grid, and send your server the search in place of the keys.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Entry = ({int id, String task, double hours});

/// In place of your server: it has 20,000 entries and takes half a second.
class Server {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];
  static const pause = Duration(milliseconds: 500);

  final all = <Entry>[
    for (var i = 0; i < 20000; i++)
      (id: i, task: tasks[i % 3], hours: (i * 7 % 15 + 1) / 4),
  ];

  Future<(List<Entry>, int)> entries({
    required int from,
    required int count,
    required String? sortBy,
    required bool descending,
  }) async {
    await Future<void>.delayed(pause);
    final sorted = [...all];
    if (sortBy != null) {
      sorted.sort((a, b) {
        final order = sortBy == 'task'
            ? a.task.compareTo(b.task)
            : a.hours.compareTo(b.hours);
        if (order == 0) return a.id.compareTo(b.id);
        return descending ? -order : order;
      });
    }
    return (sorted.skip(from).take(count).toList(), all.length);
  }

  /// Gives the reasons for those it refuses.
  Future<Map<int, String>> save(Iterable<Entry> entries) async {
    await Future<void>.delayed(pause);
    final refused = <int, String>{};
    for (final entry in entries) {
      if (entry.hours > 12) {
        refused[entry.id] = '12 hours at most';
      } else {
        all[entry.id] = entry;
      }
    }
    return refused;
  }
}

class LoadEntries extends StatefulWidget {
  const LoadEntries({super.key});
  @override
  State<LoadEntries> createState() => _LoadEntriesState();
}

class _LoadEntriesState extends State<LoadEntries> {
  final server = Server();

  late final entries = RawDataGridController<Entry>.lazy(
    rowKey: (entry) => entry.id,
    load: (request) async {
      final (rows, count) = await server.entries(
        from: request.first,
        count: request.count,
        sortBy: request.sortColumn,
        descending: request.sortDirection == RawSortDirection.descending,
      );
      return RawDataGridResponse(rows: rows, rowCount: count);
    },
    save: (changes) async {
      final refused = await server.save([
        for (final change in changes) change.after,
      ]);
      return RawDataGridSaved(refused: refused);
    },
    columns: [
      RawDataGridColumn.number(
        id: 'id',
        label: 'No.',
        width: 96,
        valueOf: (entry) => entry.id + 1,
      ),
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 150,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 96,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
        withValue: (entry, hours) =>
            (id: entry.id, task: entry.task, hours: hours?.toDouble() ?? 0),
      ),
    ],
  );

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
    child: ExpressiveDataGrid(
      controller: entries,
      semanticLabel: 'Time entries',
    ),
  );
}
```
