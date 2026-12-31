# People and agents

## `AntSender`

The field where someone writes to a person or an agent.

`AntSender(…)`

- `required ValueChanged<String>? onSubmitted`: Called with the text when it is sent, which also empties the field; null disables it.
- `required String sendLabel`: The name of the button to send, for a screen reader.
- `bool isGenerating = false`: Whether an answer is being written.
- `VoidCallback? onStop`: Called to stop the answer; null means it can't be stopped.
- `String? stopLabel`: The name of the button to stop, for a screen reader.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty.
- `Widget? leading`: What is before the text, such as a button.
- `Widget? attachments`: Something above the text that is sent with it, such as files.
- `List<Widget> actions = const []`: The buttons below the text.
- `int maxLines = 8`: The largest number of lines; a longer text scrolls.
- `String? suggestion`: A suggested text.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; `hintText` when null.

Has to be true: `onStop == null || stopLabel != null`.

## `AntContextMenu`

Commands on a right click or a long press.

`AntContextMenu(…)`

- `required List<AntDropdownItem> items`: The entries, in order.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: The widget that has the menu.

## Its pieces

`AntDropdownItem(…)`: An entry of an `AntDropdown`: an action, a menu of its own, a title or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? icon`: An icon before the label.
- `String? extra`: A grey text at the end, usually the keyboard shortcut.
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool danger = false`: Whether the action is destructive, such as deleting.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when the action is chosen.

`AntDropdownItem.header(…)`: A title above some actions. Without `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`AntDropdownItem.divider(…)`: A line between two groups of actions. Without `label`, `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.
