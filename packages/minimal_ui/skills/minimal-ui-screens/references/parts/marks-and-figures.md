# Marks and figures

## `MinimalStatRow`

Statistics side by side, equally high.

`MinimalStatRow(…)`

- `required List<Widget> children`: The stats.

`MinimalStatRow.joined(…)`: Two to four stats in one frame, with lines between them.

## `MinimalStatusBadge`

The status of a record, as a small label with a border and a dot.

`MinimalStatusBadge(label, …)`

- `Widget label`: The label; null with `MinimalStatusBadge.status`.
- `MinimalTone tone = MinimalTone.neutral`: What it means, which gives it its colour.
- `bool dot = true`: Whether it has a dot.

`MinimalStatusBadge.status(…)`: A badge with the name and the colour of `status`. Also takes `MinimalTaskStatus status`. Without `label`, `tone`, `dot`.

## `MinimalPriorityIcon`

How urgent a piece of work is, as three bars.

`MinimalPriorityIcon(priority, …)`

- `MinimalPriority priority`: The priority.
- `double? size`: Its width and height, which grow with the reader's text size; null uses the style's, or 16.
- `VoidCallback? onPressed`: Called when pressed; null for an icon that can't be pressed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `MinimalSegmentBar`

A count out of a small whole.

`MinimalSegmentBar(…)`

- `required int value`: How many segments are filled.
- `required int total`: How many segments there are, at most 24.
- `MinimalTone tone = MinimalTone.success`: What it means, which gives the filled segments their colour.
- `String? label`: A word after the numbers, such as "done"; null shows no numbers.
- `double? labelWidth`: The width of the numbers with `label`, so that several bars below each other line up.
- `bool showPercent = false`: Whether the percentage stands at the end.
- `String? semanticLabel`: What a screen reader reads; `MinimalLocalizations.countOf` when null.

Has to be true: `total >= 0 && total <= 24`; `value >= 0`.

## `MinimalFormat`

Money, days and times, in the format of the app's language.

## Its pieces

`MinimalPriority`: `urgent`, `high`, `medium`, `low`, `none`

`MinimalTaskStatus`: `backlog`, `todo`, `active`, `done`, `paused`, `cancelled`

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`
