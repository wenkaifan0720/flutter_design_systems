# Over the page

## `showSpectrumAlert`

Asks a question that must be answered, true for the main button.

`showSpectrumAlert(…)` gives `Future<bool?>`: Opens an alert and returns true when its main button is pressed, false for another button, and null when the user closes it another way.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `String? semanticLabel`: The name for a screen reader.

## `SpectrumAlertDialog`

That question: two or three buttons, the main one last.

`SpectrumAlertDialog(…)`

- `required Widget title`: The title, usually a question.
- `required Widget content`: A text that says what happens then.
- `required String actionLabel`: The label of the main button.
- `String? cancelLabel`: The label of the button to cancel; null for none.
- `String? secondaryLabel`: The label of a third button; null for none.
- `VoidCallback? onSecondary`: Called when the third button is pressed, which also closes the alert.
- `SpectrumAlertVariant variant = SpectrumAlertVariant.confirmation`: The kind, which sets the icon and the colour of the main button.
- `SpectrumDialogSize size = SpectrumDialogSize.m`: The width.

## `showSpectrumDialog`

Opens a larger panel, such as a form.

`showSpectrumDialog<T>(…)` gives `Future<T?>`: Opens a dialog and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = false`: A press beside it closes it only with `barrierDismissible`.
- `String? semanticLabel`: The name for a screen reader.

## `SpectrumSideSheet`

Details beside the work.

`SpectrumSideSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, with the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `RawSheetEdge edge = RawSheetEdge.end`: The side of the window.
- `required Widget child`: The content.

## `SpectrumContextMenu`

Commands on a right click or a long press.

`SpectrumContextMenu(…)`

- `required List<SpectrumMenuEntry> entries`: The rows, in order.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: The widget that the menu is for.

## Its pieces

`RawSheetEdge`: `start`, `end`

`SpectrumAlertVariant`: `confirmation`, `information`, `destructive`, `warning`, `error`

`SpectrumDialogSize`: `s`, `m`, `l`, `xl`

`SpectrumMenuEntry(…)`: A row of a `SpectrumMenu`: an action, a submenu, a title or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when it is pressed.

`SpectrumMenuEntry.header(…)`: A title above some actions. Without `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumMenuEntry.divider(…)`: A line between two groups of actions. Without `label`, `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.
