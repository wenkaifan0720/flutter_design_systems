# Tools and work

## `SpectrumActionButton`

A tool: words, an icon or both in a square box.

`SpectrumActionButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget child`: The label; null for a button with only an icon.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: An icon before the label.
- `bool? quiet`: Whether it has a background only on hover; when null, as in its group, or false without one.
- `SpectrumSize? size`: The size; when null, that of its group, or medium without one.
- `SpectrumStaticColor? staticColor`: White or black, for a button on a picture or a coloured background; when null, as in its group.
- `bool pending = false`: Whether the action is still running; presses are then ignored.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`SpectrumActionButton.icon(…)`: A button with only an icon. Needs `icon`, `semanticLabel`. Without `child`.

## `SpectrumToggleButton`

A tool that is on or off.

`SpectrumToggleButton(…)`

- `required bool isSelected`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `required Widget child`: The label; null for a button with only an icon.
- `Widget? icon`: An icon before the label.
- `bool? quiet`: Whether it has a background only on hover or while it is on; when null, as in its group.
- `bool? emphasized`: Whether it has the accent colour while it is on, instead of black; when null, as in its group.
- `SpectrumSize? size`: The size; when null, that of its group, or medium without one.
- `SpectrumStaticColor? staticColor`: White or black, for a button on a picture or a coloured background; when null, as in its group.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`SpectrumToggleButton.icon(…)`: A button with only an icon. Needs `icon`, `semanticLabel`. Without `child`.

## `SpectrumActionBar`

What can be done with the rows that are chosen, over the foot of a list or a table.

`SpectrumActionBar(…)`

- `required int count`: How many rows are selected; 0 hides the bar.
- `required String Function(int) label`: Writes the text with the number.
- `required VoidCallback onClear`: Called to select nothing.
- `List<Widget> actions = const []`: The actions, each a `SpectrumActionButton`.
- `bool emphasized = false`: Whether it is dark in light mode and light in dark mode, to stand out.
- `String? clearLabel`: The name of the close button for a screen reader; "Close" in the app's language when null.
- `required Widget child`: The table or the list.

## `SpectrumStatusLight`

A coloured dot before a word, for how something stands.

`SpectrumStatusLight(…)`

- `required Widget child`: The text.
- `SpectrumTone tone = SpectrumTone.neutral`: The status, which sets the colour of the dot.
- `SpectrumHue? hue`: A colour for a category, instead of `tone`.
- `SpectrumSize size = SpectrumSize.m`: The size.

## `SpectrumTagGroup`

Several tags that belong together.

`SpectrumTagGroup(…)`

- `required List<Widget> children`: The tags.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `Widget? action`: Something after the last tag, such as a button that removes all.
- `String? emptyText`: Shown while there are no tags.
- `SpectrumSize? size`: The size of the label and the texts; when null, that of its form, or medium without one.

## `SpectrumSelectBoxes`

Large boxes with a picture, to choose one of a few things.

`SpectrumSelectBoxes<T>(…)`

- `required List<SpectrumSelectBox<T>> boxes`: The options, in order.
- `required T? value`: The selected value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables all of them.
- `Axis direction = Axis.vertical`: Whether the picture is above the label or before it.
- `String? semanticLabel`: The name for a screen reader.

`SpectrumSelectBoxes<T>.multiple(…)`: Boxes of which several can be selected. Also takes `required Set<T> selected`, `required ValueChanged<Set<T>>? onSelectionChanged`. Without `value`, `onChanged`.

## `SpectrumContextualHelp`

A small sign beside a name, with a few words about it.

`SpectrumContextualHelp(…)`

- `required Widget title`: The title of the explanation.
- `required Widget message`: The explanation.
- `Widget? footer`: Something below the explanation, such as a `SpectrumLink`.
- `bool isInfo = false`: Whether the icon is an "i" instead of a question mark.
- `SpectrumSize size = SpectrumSize.xs`: The size of the button.
- `String? semanticLabel`: The name of the button for a screen reader; "Show more" in the app's language when null.

## Its pieces

`SpectrumHue`: `blue`, `brown`, `celery`, `chartreuse`, `cinnamon`, `cyan`, `fuchsia`, `green`, `indigo`, `magenta`, `orange`, `pink`, `purple`, `red`, `seafoam`, `silver`, `turquoise`, `yellow`

`SpectrumSelectBox<T>(…)`: An option of a `SpectrumSelectBoxes`.

- `required T value`: The value it stands for.
- `required String label`: The label.
- `String? description`: A second text, shown only when the boxes are horizontal.
- `Widget? illustration`: A picture, usually a `SpectrumIllustration`.
- `bool enabled = true`: Whether it can be selected.

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

`SpectrumTone`: `neutral`, `informative`, `positive`, `notice`, `negative`
