# Rows and forms

## `FrostedSettingsGroup`

Settings of one subject in a pane, a line between each two.

`FrostedSettingsGroup(…)`

- `required List<Widget> children`: The rows, in order.
- `Widget? title`: The group's name in the tile's head (Security, Notifications).

## `FrostedSwitchRow`

A setting with its switch; the whole row turns it.

`FrostedSwitchRow(…)`

- `required Widget label`: The row's words.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new state; null leaves it inert.
- `Widget? note`: The quiet line under the label (To open the app and approve payments).
- `bool readOnly = false`: Reports the setting without taking input; see `FrostedSwitch.readOnly`.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `FrostedValueRow`

A setting that opens a page or a sheet; its answer in value, what the setting does in subtitle.

`FrostedValueRow(…)`

- `required Widget title`: The row's words.
- `required VoidCallback? onPressed`: What a press does; null leaves it still.
- `Widget? subtitle`: The quiet line under the title.
- `Widget? value`: The setting's current value: at the end, or under the title where it has no room beside it.
- `bool enabled = true`: Whether the row takes taps; false dims it to .45.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `FrostedCheckRow`

A checkbox with its words as one row.

`FrostedCheckRow(…)`

- `required Widget label`: The row's words.
- `required bool? value`: Whether it is checked; null is mixed.
- `Widget? note`: A quiet line under them.
- `ValueChanged<bool?>? onChanged`: Hands over the next state; null leaves the row inert.
- `bool enabled = true`: Whether a row that can change may change now: false paints it disabled.
- `bool tristate = false`: Whether a press goes round through mixed.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `FrostedFormSection`

The fields of a form in a pane, evenly spaced; bare on a sheet.

`FrostedFormSection(…)`

- `required List<Widget> children`: The fields, in order.
- `Widget? title`: The form's name in the tile's head.
- `bool bare = false`: No tile: the form stands on the page or a sheet's body.

## `FrostedTextFormField`

A text field that is checked in Flutter's Form.

`FrostedTextFormField(…)`

- `String? labelText`
- `Widget? label`
- `TextEditingController? controller`: The text's controller, when the page keeps one; without it the field keeps its own, started at the initial value.
- `String? initialValue`
- `FocusNode? focusNode`
- `String? hintText`
- `Widget? hint`
- `String? helperText`
- `Widget? helper`
- `Widget? leading`
- `Widget? trailing`
- `TextInputType? keyboardType`
- `TextInputAction? textInputAction`
- `bool autofocus = false`
- `bool obscureText = false`
- `Iterable<String>? autofillHints`
- `List<TextInputFormatter>? inputFormatters`
- `int? maxLength`
- `int? minLines`
- `int? maxLines = 1`
- `ValueChanged<String>? onChanged`: Called as the text changes, and with the initial text when the form resets.
- `ValueChanged<String>? onFieldSubmitted`
- `VoidCallback? onEditingComplete`
- `TextDirection? textDirection`
- `FormFieldSetter<String>? onSaved`: An optional method to call with the final value when the form is saved via `FormState.save`.
- `FormFieldValidator<String>? validator`: An optional method that validates an input.
- `String? forceErrorText`: An optional property that forces the `FormFieldState` into an error state by directly setting the `FormFieldState.errorText` property without running the validator function.
- `bool enabled = true`: Whether the form is able to receive user input.
- `AutovalidateMode? autovalidateMode`

## `FrostedDateField`

A day in a form, chosen from a calendar.

`FrostedDateField(…)`

- `String? labelText`: The text over the well, the field's spoken name and the calendar's title.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `required DateTime? value`: The day shown; null shows the `hintText`.
- `required ValueChanged<DateTime>? onChanged`: Hands over the day chosen in the calendar.
- `DateTime? firstDate`: The first day the calendar offers; null leaves it open.
- `DateTime? lastDate`: The last day the calendar offers; null leaves it open.
- `String? hintText`: What the well says before a day is chosen ("Select a date", by default).
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `FrostedDateRangeField`

A first and a last day in a form.

`FrostedDateRangeField(…)`

- `String? labelText`: The text over the well, the field's spoken name and the calendar's title.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `required RawDateRange? value`: The span shown; null, or a span with no end, shows the `hintText`.
- `required ValueChanged<RawDateRange>? onChanged`: Hands over the span chosen in the calendar, both its ends set.
- `required DateTime firstDate`: The first day the calendar offers.
- `required DateTime lastDate`: The last day the calendar offers.
- `DateTime? currentDate`: The day the calendar rings as today; the clock's when null.
- `String? hintText`: What the well says before a span is chosen (ui_core's `dateRangePickerHelpText`, "Select range" in English, by default).
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `FrostedAmountField`

Money typed into a form.

`FrostedAmountField(…)`

- `String? labelText`: The label over the well, and the field's spoken name.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `String? value`: The figure's text, when the page owns it (500.00).
- `ValueChanged<String>? onChanged`: Called as the figure changes.
- `ValueChanged<String>? onSubmitted`: Called with the figure when the keyboard's done key is pressed.
- `VoidCallback? onEditingComplete`: Called as Enter takes what is typed, the focus staying in the field (a number field's commit); null: none.
- `TextEditingController? controller`: The figure's controller, when the page keeps one.
- `FocusNode? focusNode`: The field's focus, when the page keeps one.
- `List<TextInputFormatter>? inputFormatters`: What may be typed; null: figures and the decimal point.
- `TextInputType? keyboardType`: The keyboard it asks for; null: figures with a decimal point.
- `String hintText = '0'`: What the empty well shows after the sign.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? sign = r'$'`: The currency sign before the figure, in the quiet text colour; null, none (a plain number).
- `String? suffix`: Words after the figure, in the quiet text colour (a unit: "people"); null, none.
- `FrostedAmountFieldSize size = FrostedAmountFieldSize.regular`: How large the field stands: the 64 well, or the form's 48.
- `bool centered = false`: The sign and figure on the well's centre.
- `bool showLabel = true`: Whether the `labelText` stands over the well; without it the label stays the spoken name.
- `bool autofocus = false`: Whether it takes focus when it first shows.

## `FrostedFieldPair`

Two short fields on one line.

`FrostedFieldPair(first, second)`

- `Widget first`: The field at the start.
- `Widget second`: The field at the end.

## `FrostedFilterChipGroup`

One filter out of a row of chips over a list.

`FrostedFilterChipGroup<T>(…)`

- `required List<FrostedFilterOption<T>> options`: The chips, in order.
- `required T value`: The chosen chip's value.
- `required ValueChanged<T>? onChanged`: Called with the chip chosen; null leaves the chips inert.
- `String? semanticLabel`: What a screen reader calls the row.

## `FrostedChoices`

One of a few short options as chips in a form.

`FrostedChoices<T>(…)`

- `required List<FrostedSelectOption<T>> options`: The choices, in reading order.
- `T? value`: The chosen value; null lights none.
- `ValueChanged<T>? onChanged`: Hands over the value pressed.
- `String? semanticLabel`: What a screen reader calls the group.

## `FrostedIconPicker`

One icon out of a grid.

`FrostedIconPicker(…)`

- `required List<FrostedIconChoice> icons`: The choices, in order.
- `required String? value`: The chosen choice's word; null chooses none.
- `required ValueChanged<String>? onChanged`: Called with the chosen label; null leaves them inert.
- `String? label`: What a screen reader calls the group.
- `bool labelled = false`: Whether `label` is written over the wells as a field's label.

## `FrostedPickerRow`

A choice with a mark and two lines that opens a list.

`FrostedPickerRow(…)`

- `required Widget label`: The label over the well (From, To).
- `required Widget title`: The choice's name (Everyday).
- `required VoidCallback? onPressed`: What a press does (opens the picker); null leaves it inert.
- `Widget? leading`: The choice's mark, before the text.
- `Widget? subtitle`: The quiet line under the title (Checking ·· 4821).
- `Widget? trailing`: What stands at the end before the chevron: the account's balance.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `FrostedRowGroup`

Rows without a pane, for a page that is one list.

`FrostedRowGroup(…)`

- `required List<Widget> children`: The rows, in order.
- `bool timeline = false`: Whether a line runs down the rows' marks.
- `bool hairlines = false`: Whether a hairline stands between two rows.

## `FrostedRowEnd`

An amount over a small note at a row's end.

`FrostedRowEnd(…)`

- `required Widget amount`: The figure.
- `Widget? note`: A quiet line under the figure.
- `Widget? noteIcon`: A glyph before the note.
- `FrostedTone? noteTone`: The note's tone; null for the quiet text colour.

## Its pieces

`FrostedAmountFieldSize`: `regular`, `small`

`FrostedFilterOption<T>(value, label)`

- `T value`: What choosing it sets.
- `Widget label`: The chip's words.

`FrostedIconChoice(icon, label)`

- `Widget icon`: The choice's glyph.
- `String label`: What a screen reader calls it, and its value.

`FrostedSelectOption<T>(value, label, …)`

- `T value`: What choosing it hands to `FrostedSelect.onChanged`.
- `Widget label`: Its text, in the well once chosen and in the menu.
- `Widget? note`: A quiet note at the end of its menu row.
- `bool enabled = true`: Whether it can be chosen; a disabled one stands faded in the menu.

`FrostedTone`: `quiet`, `info`, `success`, `warning`, `danger`
