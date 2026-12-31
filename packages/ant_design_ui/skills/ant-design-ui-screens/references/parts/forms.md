# Forms

## `AntForm`

The fields of a form, evenly spaced and of one size.

`AntForm(…)`

- `required List<Widget> children`: The fields, and anything between them.
- `AntSize size = AntSize.middle`: The size of the fields.
- `AntFieldVariant variant = AntFieldVariant.outlined`: How the fields look on a desktop.
- `AntLabelPosition labelPosition = AntLabelPosition.top`: Where the labels are.
- `double labelWidth = 120`: The width of the labels when they are before the fields.

## `AntField`

A name and a line of help round a control that has none of its own.

`AntField(…)`

- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of the control.
- `bool? mergeSemantics`: Whether a screen reader reads the label, the control and the help text as one; when null, the control decides.
- `required Widget child`: The control.

## `AntUploadList`

The files that were taken, on their way or there.

`AntUploadList(…)`

- `required List<AntUploadFile> files`: The files.

## `AntUploadPictures`

The pictures that were taken, in small squares.

`AntUploadPictures(…)`

- `required List<AntUploadFile> files`: The pictures.
- `VoidCallback? onAdd`: Called when the button to add a picture is pressed; null shows no button.
- `String? addLabel`: The label of the button to add a picture.
- `int? maxCount`: The largest number of pictures.

Has to be true: `onAdd == null || addLabel != null`.

## `AntHoldToConfirm`

A button that has to be held, for a step that should never happen by accident.

`AntHoldToConfirm(…)`

- `required String label`: The label, which says what holding does.
- `required RawConfirmCallback? onConfirm`: Called when it was held long enough; null disables it.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it must be held.
- `String? workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The label when it is done; "Done" in the app's language when null.
- `Widget? icon`: An icon before the label; null for none.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; when null, Flutter reports it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `AntColorPanel`

All colours, open on the page.

`AntColorPanel(…)`

- `required Color value`: The colour.
- `required ValueChanged<Color> onChanged`: Called with the new colour while it changes.
- `bool showAlpha = true`: Whether the opacity can be chosen too.
- `Map<String, Color>? presets`: Colours to choose from, with their names for a screen reader.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntLabelPosition`: `top`, `side`

`AntSize`: `small`, `middle`, `large`

`AntUploadFile(…)`: A file of an `AntUploadList` or an `AntUploadPictures`.

- `required String name`: The name.
- `AntUploadStatus status = AntUploadStatus.done`: The status, which sets the mark.
- `double? progress`: How much of it is uploaded, from 0 to 1; null when that isn't known.
- `Widget? picture`: A small picture of it, for an `AntUploadPictures`.
- `VoidCallback? onPressed`: Called when it is pressed, such as to open it.
- `VoidCallback? onRemove`: Called when its delete button is pressed; null shows no button.
