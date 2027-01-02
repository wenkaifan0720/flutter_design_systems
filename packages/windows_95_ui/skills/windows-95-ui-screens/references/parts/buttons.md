# Buttons

## `Win95ToolButton`

A flat button of a tool bar, which rises under the mouse.

`Win95ToolButton(…)`

- `Widget? icon`: A picture, 16 pixels large.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `bool? isSelected`: Whether it is switched on; null for a command that can't be.
- `String? semanticLabel`: The name for a screen reader; null uses the `child`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Holds its states, for you to listen to; null creates one.
- `Widget? child`: Its label, usually a `Text`.

Has to be true: `icon != null || child != null`; `child != null || semanticLabel != null`.

## `Win95HelpButton`

A small button with a question mark.

`Win95HelpButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `String semanticLabel = 'Help'`: The name for a screen reader, in the language of the app.
- `FocusNode? focusNode`: The focus node; null creates one.
