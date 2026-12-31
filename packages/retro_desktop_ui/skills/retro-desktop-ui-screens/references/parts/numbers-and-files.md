# Numbers and files

## `RetroDesktopStats`

Three or four large numbers beside each other.

`RetroDesktopStats(stats, …)`

- `List<(String, String, String?)> stats`: The numbers, each with its label and its unit.
- `bool etched = true`: Whether there is a line above them.

## `RetroDesktopFigureHero`

The one number a page is about, with what it means.

`RetroDesktopFigureHero(…)`

- `required String value`: The number, as text.
- `required Widget title`: What it means, such as "Showers".
- `Widget? unit`: The unit of the number.
- `Widget? subtitle`: The text below the title.
- `List<(String, String, String?)> reads = const []`: More numbers, each with its label and its unit, which can be null.
- `String? summary`: A sentence beside or below the rest.

## `RetroDesktopDayBars`

A bar for each of a few days, with its number above it.

`RetroDesktopDayBars(…)`

- `required List<double> values`: The numbers.
- `required List<String> labels`: The label below each bar.
- `double? limit`: Where the line is; null for none.
- `double? max`: The number at the top of the chart; null takes the greatest of `values`.
- `String? semanticLabel`: The name for a screen reader, which is also what the values are called.
- `String? semanticSummary`: What a screen reader reads after the name, such as "Limit 50".
- `bool showTableToggle = false`: Whether one can open a table of the values below the chart.
- `String? labelHeader`: The title of the table's first column; null leaves it empty.

Has to be true: `max == null || max > 0`.

## `RetroDesktopThumbGauge`

A bar that shows how much of something is used.

`RetroDesktopThumbGauge(…)`

- `required double share`: How much is used, from 0 to 1.

## `RetroDesktopFolderGrid`

Folders as icons.

`RetroDesktopFolderGrid(…)`

- `required List<RetroDesktopFolder> items`: The folders.

## `RetroDesktopFileGrid`

Files as icons.

`RetroDesktopFileGrid(…)`

- `required List<RetroDesktopFile> items`: The files.

## `RetroDesktopTreeBars`

Names with a bar for the share of each.

`RetroDesktopTreeBars(…)`

- `required List<RetroDesktopTreeRow> rows`: The rows.
- `Widget? totalName`: The name of the total, below the rows.
- `String? total`: The total, as text.
- `String? semanticLabel`: The name for a screen reader, such as "Disk use".
- `RawChartInteraction interaction = RawChartInteraction.tapOnly`: What a press does: choose a row, choose one by dragging too, or leave the press to what the bars are in.

## Its pieces

`RawChartInteraction`: `tapAndDrag`, `tapOnly`, `dragOnly`, `hoverOnly`

`RetroDesktopFile(name, …)`: A file of a `RetroDesktopFileGrid`.

- `String name`: Its name.
- `required String kind`: What kind of file it is, such as "PDF", on a small label.
- `String? subtitle`: The text below its name.
- `Widget? art`: A picture in place of the file.
- `bool selected = false`: Whether it is selected.
- `VoidCallback? onPressed`: Called when pressed; null disables it.

`RetroDesktopFolder(name, …)`: A folder of a `RetroDesktopFolderGrid`.

- `String name`: Its name.
- `Widget? icon`: The icon on the folder.
- `Widget? art`: A picture in place of the folder.
- `String? subtitle`: The text below its name.
- `bool selected = false`: Whether it is selected.
- `VoidCallback? onPressed`: Called when pressed; null disables it.

`RetroDesktopTreeRow(name, value, …)`: A row of a `RetroDesktopTreeBars`.

- `String name`: Its name.
- `String value`: Its number, as text.
- `required double share`: Its share of the whole, from 0 to 1.
- `int level = 0`: How far it is indented; 0 is not at all.
- `bool? isExpanded`: Whether the triangle before it shows that it is open; null shows no triangle.

Has to be true: `level >= 0`.
