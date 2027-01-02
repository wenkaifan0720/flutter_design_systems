# Buttons

## `MacOs9BevelButton`

A square button, for a tool or a picture.

`MacOs9BevelButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `required Widget child`: A picture or a short text.
- `bool? isSelected`: Whether it is down, for a button that stays so; null for one that doesn't.
- `String? semanticLabel`: The name for a screen reader, in place of the text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## `MacOs9HelpButton`

A round button with a question mark.

`MacOs9HelpButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `String semanticLabel = 'Help'`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
