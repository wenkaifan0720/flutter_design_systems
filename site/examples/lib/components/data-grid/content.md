# Data grid

A data grid is a table of thousands of rows whose cells people can select, copy and change.

**Use it** for records people work through, such as the time entries of a year.

**Use instead:**

- [Data table](../data-table/) for some dozens of rows, or for rows that open under themselves. In a grid, show the details of a row beside it or in a sheet.
- [Table](../table/) for figures people only read.
- [Tree view](../tree-view/) for things that only have a name, such as folders.

## Copy hours into a spreadsheet

Here are 2,000 entries. Sort them by Hours, then drag the mouse over some cells, copy them with Ctrl+C (Command+C on a Mac) and paste them into a spreadsheet. With a finger, tap a cell, pull one of the two dots to take in more, and hold the cells for Copy. The task stays in view while the other columns scroll.

## Change the hours

Type over a cell, or open it with Enter, a double click or a second tap, and go on with Enter or Tab. Paste a column from your spreadsheet into Hours: the grid reads numbers, money and dates in the language of the app and says how many values didn't fit. Your app gets all rows that changed at once, so that one press of Undo takes them back.

## Select entries and bill them

A column of check boxes selects rows. Tick some, and the button bills them all. With Shift a click takes all rows from the last box, and the box in the heading selects every row of the grid.

## Add up the hours of each client

Group the rows by one or more columns. Each group has its name, its number of rows and the totals of its columns, and the line at the foot has those of all rows. Press a group to close it. Then sort by Hours: the groups go by their totals, and the rows in each by their own hours.

## Open a project

A row can hold others, such as a project and its parts. Press the arrow to open it, or Enter in its first cell. People copy and change these rows like any others.

## Load entries from a server

Here are 20,000 entries on a pretended server, which takes half a second to answer. Drag the scroll bar: grey bars stand for rows on their way, as high as the rows, so that nothing moves when they come. Sort by Hours, and the server sorts. Then type 13 into Hours: the server refuses it, the old value comes back, and a tooltip at the cell says why. Enter opens it again with the 13.

Your app writes `load`, which answers with some of the rows and how many there are, and `save`, if people may change them. The grid asks for the rows that people stop at and for those a screen further on. It uses no answer that comes after another sort or search, and shows a button to try again where `load` fails.

A column of check boxes selects the rows that are loaded, and has no box in its heading. For a choice such as "All 12,400 entries", put a button beside the grid, and send your server the search in place of the keys.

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

It is loaded from in the same way. Answers that take a few milliseconds show no grey bars, not even while people drag the scroll bar over a million rows. Give the columns that people sort by an index, so that the answers stay quick. This is `load` with a [drift](https://pub.dev/packages/drift) database.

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
