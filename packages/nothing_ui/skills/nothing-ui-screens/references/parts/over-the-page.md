# Over the page

## `showNothingDialog`

Opens a dialog and returns what it was closed with.

`showNothingDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `showNothingDatePicker`

Opens a dialog with a calendar and returns the chosen day.

`showNothingDatePicker(…)` gives `Future<DateTime?>`: Opens a dialog with a calendar, and returns the chosen day, or null.

- `required BuildContext context`: A context inside the app.
- `DateTime? initialDate`: The day that is chosen at first.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawCalendarUnit unit = RawCalendarUnit.day`: With `unit` it is for a whole week, month, quarter or year, and returns its first day.
- `DateTime? currentDate`: Today; null takes the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `int? firstWeekday`
- `bool? showWeekNumbers`
- `NothingStyle? calendarStyle`: `calendarStyle` is the style of the calendar, over `NothingThemeData.calendarStyle`.
- `String? semanticLabel`: The name for a screen reader.

## `NothingSheet`

A sheet at the bottom, with a title, its content and buttons.

`NothingSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button; null shows none.
- `ScrollController? scrollController`: The scroll controller of `child`, so that a drag moves the sheet when the content is at its top.
- `required Widget child`: What is on it.

## `NothingSideSheet`

A sheet at the side.

`NothingSideSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button; null shows none.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it is at.
- `required Widget child`: What is on it.

## `NothingContextMenu`

A menu that opens on a right click or a long press.

`NothingContextMenu(…)`

- `required List<RawMenuEntry> entries`: The entries of the menu.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What the menu is for.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

`RawSheetEdge`: `start`, `end`
