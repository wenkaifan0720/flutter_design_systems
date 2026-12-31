# Over the page

## `showBrutalDialog`

Shows a dialog and gives back its answer.

`showBrutalDialog<T>(…)` gives `Future<T?>`: Shows the dialog of `builder`, usually a `BrutalDialog`, in the middle of the window over a darker page.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: Escape and the back button close it, and with `barrierDismissible` a tap outside it too.

## `BrutalDialogAction`

A cell at the foot of a BrutalDialog.

`BrutalDialogAction(…)`

- `required Widget label`: The label: a `Text` or any widget.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `bool isDefaultAction = false`: Whether it is the main action of the dialog; it then has the accent colour.
- `bool isDestructiveAction = false`: Whether the action destroys something; it is then in the danger colour.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `BrutalSheet`

The sheet that showBrutalSheet raises: a title, its content, its foot.

`BrutalSheet(…)`

- `Widget? title`: Its title, a heading.
- `VoidCallback? onClose`: Called when its close button is pressed; null shows no close button.
- `String? closeLabel`: The label of the close button for a screen reader; null uses "Close" in the reader's language.
- `ScrollController? controller`: The scroll controller of its content.
- `Widget? child`: The content as one widget.
- `List<Widget>? slivers`: The content as slivers.
- `List<Widget> footer = const []`: The widgets below the content, one under the other.

Has to be true: `(child == null) != (slivers == null)`.

## `BrutalContextMenu`

Commands on a right click or a long press.

`BrutalContextMenu(…)`

- `required List<BrutalMenuItem> items`: The items, from the top.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`BrutalMenuItem(…)`: An item of a `BrutalMenu`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the item is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether the item is the current choice; its text is then bold, with a mark at the end.
- `String? shortcut`: The shortcut shown at the end, as a text such as `⌘S`.
- `MenuSerializableShortcut? activator`: The shortcut shown at the end when there is no `shortcut`, as the platform writes it: `⌘S` on a Mac and `Ctrl+S` elsewhere.
- `bool isDestructiveAction = false`: Whether the item destroys something.
