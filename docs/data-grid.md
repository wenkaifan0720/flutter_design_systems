# Data grid

A data grid is a table of thousands of rows whose cells people can select, copy and change.

**Use it** for records people work through, such as the time entries of a year.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table.md) for some dozens of rows, or for rows that open under themselves. In a grid, show the details of a row beside it or in a sheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table.md) for figures people only read.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view.md) for things that only have a name, such as folders.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-grid/cupertino.md).

## Copy hours into a spreadsheet

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: AntDataGrid(
      controller: entries,
      semanticLabel: 'Time entries',
      layout: layout,
      onLayoutChanged: (now) => setState(() => layout = now),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CopyHours()),
  ),
);
```

## Change the hours

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        width: 90,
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
        width: 90,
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
          child: AntDataGrid(
            controller: entries,
            semanticLabel: 'Time entries',
            onRowsChanged: (changes) {
              changed.add(changes);
              put([for (final change in changes) change.after]);
            },
          ),
        ),
        AntButton(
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

void main() => runApp(
  const AntApp(
    home: Center(child: ChangeHours()),
  ),
);
```

## Select entries and bill them

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        width: 90,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
      ),
      RawDataGridColumn.yesNo(
        id: 'billed',
        label: 'Billed',
        width: 90,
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
          child: AntDataGrid(
            controller: entries,
            semanticLabel: 'Time entries',
          ),
        ),
        ListenableBuilder(
          listenable: entries,
          builder: (context, _) => AntButton(
            type: AntButtonType.primary,
            onPressed: entries.selectedCount == 0 ? null : bill,
            child: Text('Bill ${entries.selectedCount} entries'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BillEntries()),
  ),
);
```

## Add up the hours of each client

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: AntDataGrid(
      controller: entries,
      semanticLabel: 'Hours of each client',
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: AddUpHours()),
  ),
);
```

## Open a project

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: AntDataGrid(controller: projects, semanticLabel: 'Projects'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: OpenProjects()),
  ),
);
```

## Load entries from a server

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        width: 90,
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
        width: 90,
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
    child: AntDataGrid(controller: entries, semanticLabel: 'Time entries'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: LoadEntries()),
  ),
);
```

## Groups from a server

With `groupBy` the grid first asks for the groups, and for the rows in one once people open it. `totals` in an answer are the sums of the last line.

```dart
load: (request) async {
  if (request.groupColumn == 'client') {
    final answer = await api.clients();
    return RawDataGridResponse.groups([
      for (final client in answer.clients)
        RawDataGridGroup(
          client.id,
          label: client.name,
          rowCount: client.entries,
          totals: {'hours': client.hours},
        ),
    ], totals: {'hours': answer.hours});
  }
  final answer = await api.entries(
    client: request.group['client'],
    from: request.first,
    count: request.count,
  );
  return RawDataGridResponse(
    rows: answer.entries,
    rowCount: answer.count,
  );
}
```

## A database on the device

It is loaded from in the same way. Answers that take a few milliseconds show no bars, not even while people drag the scroll bar over a million rows. Give the columns that people sort by an index, so that the answers stay quick. This is `load` with a [drift](https://pub.dev/packages/drift) database.

```dart
load: (request) async {
  final entries = database.entries;
  final isFound = entries.task.contains(request.query);
  final rows = database.select(entries)
    ..where((_) => isFound)
    ..orderBy([
      if (request.sortColumn case final column?)
        (_) => OrderingTerm(
          expression: entries.columnsByName[column]!,
          mode: request.sortDirection == RawSortDirection.descending
              ? OrderingMode.desc
              : OrderingMode.asc,
        ),
      (_) => OrderingTerm(expression: entries.id),
    ])
    ..limit(request.count, offset: request.first);
  return RawDataGridResponse(
    rows: await rows.get(),
    rowCount: await entries.count(where: (_) => isFound).getSingle(),
  );
}
```

## Parameters

- `controller`: Holds the rows and the columns.
- `semanticLabel`: What a screen reader calls the grid.
- `layout`: The widths and the order people chose, and the columns they hid, as `onLayoutChanged` gave them.
- `onLayoutChanged`: Called with the new layout when people have changed it.
- `onRowsChanged`: Called with the rows that people have changed, all at once for what they paste.
- `cellBuilder`: Builds a cell in place of its text, such as an `AntTag`; return null for a cell with its text.
- `size`: The size of the cells.
- `bordered`: Whether there are lines between the columns and a border around the grid.

API: [AntDataGrid](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntDataGrid-class.html)

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrows go from cell to cell, Home and End to the ends of the row, and Page Up and Page Down go a screen; with Ctrl (Command on a Mac) they go as far as the grid does. Up from the first row goes to the headings, where Enter sorts. Shift with any of these selects several cells, Shift+Space the whole row, Ctrl+Space the column and Ctrl+A everything.
- **Changing.** A letter writes over the cell, and Enter opens it with what is in it. Then Enter puts the value there and goes down, Tab goes to the next cell that can be changed, Escape leaves it as it was, and Ctrl+Enter puts the value into all selected cells. Alt+Enter begins a new line. Delete empties the selected cells, and Space turns a yes or no over. A value that can't be read stays in the cell with the reason under it. A row that is changed keeps its place, also in a sorted grid, until people go to another one.
- **Groups and totals.** Enter or Space closes a group and opens it again. While people search, all groups that are left are open. Nothing can be typed or pasted into a name or a total, and a paste goes on in the next row. A copy takes them along. Groups keep their places when people change a cell, and the changed row goes to its group once they go to another row.
- **Rows on their way.** The arrows, Page Down and Ctrl+End go through them, and a screen reader says "Loading", then the cell once it is there. Copying loads the rows that are missing first, up to 10,000, and says so; a copy never has fewer rows than were selected. Groups from a server are closed at first.
- **What a server refuses.** The cell is marked until people change it again. A message counts what wasn't saved, and has a button to go there, or to try again after the connection was lost.
- **Columns.** Drag the end of a heading to make its column wider, or a heading to move its column. A right click on a heading, or a finger that holds it, opens a menu to hide columns and show them. Pinned columns stay in view. In a narrow window they scroll with the others, so that there is room for these.
- **Screen readers.** Where you go is read: along a row the heading and the value, down a column the name of the row and the value. While an arrow key is held nothing is said until it stops. A group says how many rows it has and whether it is open, and a row that is in another how deep it stands. Edit, Copy and Paste are actions of each cell.
- **Language.** Numbers, money and dates are written, read, sorted and copied as in the language of the app.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. All rows are equally high and grow with larger text; a word too long for its column ends in an ellipsis.
- **Motion.** Columns glide to their new places when one is moved, and the arrow turns as a group opens. With Reduce Motion they are there at once.
