# Text area: `ExpressiveTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ExpressiveTextField`](text-field.md) for an answer of a few words.
- [`ExpressiveMentions`](mentions.md) when the text should name people, dates or files.
- [`ExpressiveCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ExpressiveTextArea(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Whether it is filled or has a border.
- `bool rounded = false`: Whether it is rounder.
- `bool tonal = false`: Whether it has the tonal colours.
- `String? labelText`: The label.
- `Widget? label`: A widget in place of `labelText`.
- `bool alwaysMinimizeLabel = false`: Whether the label is always small, also while the field is empty.
- `String? hintText`: Shown while the field is empty and its label is small.
- `Widget? hint`: A widget in place of `hintText`.
- `String? suggestion`: How the text could go on, as `ExpressiveTextField.suggestion`.
- `Widget? leading`: An icon at the start.
- `Widget? trailing`: An icon or a small button at the end.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, as `ExpressiveTextField.errorText`.
- `Widget? error`: A widget in place of `errorText`.
- `int? maxLength`: The most characters.
- `int? minLines = 3`: How many lines it shows at least.
- `int? maxLines`: How many lines it grows to before it scrolls; null for no limit.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The button on an on-screen keyboard; a new line when null.
- `TextCapitalization textCapitalization = TextCapitalization.sentences`: Which letters the on-screen keyboard makes capital.
- `List<TextInputFormatter>? inputFormatters`: Rules that change the text while it is typed.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when the button on the keyboard is pressed, if `textInputAction` isn't a new line.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `GestureTapCallback? onTap`: Called when the field is pressed.
- `String? semanticLabel`: The name for a screen reader; when null, `labelText` or else `hintText`.
- `Widget Function(Widget)? decorate`: Wraps only the input, as `ExpressiveTextField.decorate`.
- `TextStyle? textStyle`: The style of the text.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns the error text, or null when the text is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself; when null, only with the `Form`.
- As in `ExpressiveTextField`: `labelPosition`.

## Its pieces

`ExpressiveLabelPosition`: `inside`, `cutout`

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class WriteNote extends StatefulWidget {
  const WriteNote({super.key});

  @override
  State<WriteNote> createState() => _WriteNoteState();
}

class _WriteNoteState extends State<WriteNote> {
  int lines = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpressiveTextArea(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          onChanged: (note) => setState(
            () => lines = note.isEmpty ? 0 : note.split('\n').length,
          ),
        ),
        const SizedBox(height: 12),
        Text('Lines: $lines'),
      ],
    ),
  );
}
```
