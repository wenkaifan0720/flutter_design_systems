# Over the page

## `showWeDialog`

Opens a dialog and waits for its answer.

`showWeDialog<T>(…)` gives `Future<T?>`: Opens the `WeDialog` that `builder` builds, and returns the value it is closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `showWeActionSheet`

A few things to do with one thing, from the foot of a phone.

`showWeActionSheet(…)` gives `Future<void>`: Opens a `WeActionSheet` with `actions`, or in a wide window a menu where the user pressed.

- `required BuildContext context`: A context inside the app.
- `required List<WeSheetAction> actions`: The actions.
- `Widget? title`: The title.
- `Widget? message`: The text below the title.
- `Widget? cancelLabel`: The label of the button that cancels.
- `String? semanticLabel`: The name for a screen reader.

## `WeSheetAction`

One row of that sheet.

`WeSheetAction(label, …)`

- `String label`: The label.
- `required VoidCallback? onPressed`: Called when the action is pressed, after the sheet has closed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something.

## `showWeDatePicker`

Asks for a day.

`showWeDatePicker(…)` gives `Future<DateTime?>`: Opens a calendar in a sheet.

- `required BuildContext context`: A context inside the app.
- `DateTime? initialDate`: The day that is chosen at first.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawCalendarUnit unit = RawCalendarUnit.day`: With `unit` it is for a whole week, month, quarter or year, and returns its first day.
- `DateTime? currentDate`: Today; null takes the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `int? firstWeekday`
- `bool? showWeekNumbers`
- `Widget? title`: The title.
- `WeStyle? calendarStyle`: `calendarStyle` is the style of the calendar, over `WeThemeData.calendarStyle`.
- `String? semanticLabel`: The name for a screen reader.

## `WeSideSheet`

A sheet as tall as the window at its side.

`WeSideSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, with the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `RawSheetEdge edge = RawSheetEdge.end`: The side of the window.
- `bool flush = false`: Whether `child` has no space at its sides, such as for rows.
- `required Widget child`: The content.

## `WeContextMenu`

Commands on a right click or a long press.

`WeContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: The widget that the menu is for.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

`RawSheetEdge`: `start`, `end`
