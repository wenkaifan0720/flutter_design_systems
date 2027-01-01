# Rows and forms

## `GlassRowAccessory`

The arrow or the tick at the end of a row.

`GlassRowAccessory`: `none`, `chevron`, `checkmark`

## `GlassSliverListSection`

A group for hundreds of rows.

`GlassSliverListSection<T>(…)`

- `Widget? header`: A short title above the rows, as a `GlassListSection`'s.
- `Widget? footer`: Words under the rows, as a `GlassListSection`'s.
- `required List<T> items`: The items, in order.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds an item's row, mostly a `GlassListRow`.
- `Object Function(T)? keyOf`: Tells items apart as they come and go; the item itself when null.
- `String? indexLabel`: Its letter in the `GlassListIndex` around the scroll view, as a `GlassListSection.indexLabel`.
- `GlassListStyle style = GlassListStyle.grouped`: Cards, or rows from one side of the page to the other; the page's colour is yours then: white, black in the dark.
- `EdgeInsetsGeometry? margin`: The room beside the rows, as a `GlassListSection`'s.
- `Brightness? brightness`: Light or dark; null follows the platform.

## `GlassListIndex`

The letters at the side of a long list, which go to its groups. A GlassList has them by itself once its groups have an indexLabel.

`GlassListIndex(…)`

- `EdgeInsetsGeometry? padding`: The room at the top and the bottom of `child` that bars take, which the letters keep clear of: what the list itself leaves there.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `required Widget child`: The scroll view.

## `RawListSelection`

Lets people choose rows of a list or cards of a grid: with the arrow keys, several by drawing along the circles of rows while `editing`, or with a frame.

`RawListSelection<T>(…)`

- `required List<T> values`: The rows that can be chosen, from top to bottom, also those that aren't built yet.
- `required Set<T> selected`: The rows that are chosen.
- `required ValueChanged<Set<T>>? onChanged`: Called with the rows chosen by a key or a click; null when nothing can be chosen.
- `bool multiple = false`: Whether several rows can be chosen.
- `bool editing = false`: Whether several rows are being chosen, to do something with them.
- `ValueChanged<bool>? onEditingChanged`: Called with true when two fingers tap a row or are drawn over some while `editing` is off.
- `bool arrowsSelect = true`: Whether the arrow keys and letters choose the row that they go to.
- `bool grid = false`: Whether the items stand side by side in rows, as the cards of a grid.
- `WidgetBuilder? frameBuilder`: Builds the frame that a mouse draws round cards to choose them, as on the desktop of a Mac; null when it draws none.
- `String Function(T)? labelOf`: The text by which a typed letter finds a row; null when letters do nothing.
- `ValueChanged<T>? onActivate`: Called with the row to open: by Enter, and by a double click.
- `required Widget child`: The list, with a `RawListSelectionItem` for each row.

Has to be true: `multiple || !editing && onEditingChanged == null`; `multiple || frameBuilder == null`.

## `RawListSelectionItem`

One row or card of a RawListSelection.

`RawListSelectionItem<T>(…)`

- `required T value`: The value of the row in `RawListSelection.values`.
- `required Widget Function(BuildContext, RawListSelectionItemDetails) builder`: Builds the row.

## `GlassStepper`

A count to step up and down.

`GlassStepper(…)`

- `required double value`: Where it stands, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value.
- `double min = 0`: The least value.
- `double max = 100`: The greatest value.
- `double step = 1`: How far one press goes.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value; the number when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `min < max`; `step > 0`.

## `GlassHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`GlassHoldToConfirm(…)`

- `required String label`: The words on it: what holding does.
- `required RawConfirmCallback? onConfirm`: Runs once it is full; it is off when null.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; "Working" when null.
- `String? doneLabel`: The words once it is done; "Done" when null.
- `Widget? icon`: The sign before the words, if any.
- `GlassButtonSize size = GlassButtonSize.large`: How large it is.
- `bool isDestructiveAction = false`: Whether it deletes or ends something: its words are red, and red fills it.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; Flutter's error report does when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Brightness? brightness`: Light or dark glass; the platform's when null.

## Its pieces

`GlassButtonSize(…)`: How large a `GlassButton` is, at the usual size of text.

- `required double text`: The size of its words.
- `required EdgeInsetsGeometry padding`: The room around what is on it.

`GlassListStyle`: `grouped`, `plain`

`RawListSelectionItemDetails(…)`: What a `RawListSelectionItem` gives its row.

- `required bool selected`: Whether the row is chosen.
- `required FocusNode focusNode`: The focus node for the control of the row.
- `required VoidCallback press`: Chooses the row as a click does, with Shift, Cmd and Ctrl.
- `bool editing = false`: Whether several rows are being chosen (`RawListSelection.editing`).
- `Widget Function(Widget) handle`: Makes a widget what a finger or a mouse draws along to choose rows while `editing`.
