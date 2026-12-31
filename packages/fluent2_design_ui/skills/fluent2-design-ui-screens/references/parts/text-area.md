# Text area: `Fluent2TextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`Fluent2TextField`](text-field.md) for an answer of a few words.
- [`Fluent2Mentions`](mentions.md) when the text should name people, dates or files.
- [`Fluent2CodeBlock`](code-block.md) for code to read or copy.

## How it is made

`Fluent2TextArea(…)`

- `String? semanticLabel`: The name for a screen reader; when null, the surrounding form field's label.
- `String? value`: The text.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: How the text could go on; see `Fluent2TextField.suggestion`.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool invalid = false`: Whether it has a red border for an error.
- `bool readOnly = false`: Whether the text can be selected but not changed.

Fluent's Textarea has no underline face.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

Used with it: [`Fluent2FormField`](form-field.md).

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2FormField(
          labelText: 'Delivery note',
          child: Fluent2TextArea(
            onChanged: (note) => setState(
              () => lines = note.isEmpty ? 0 : note.split('\n').length,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Lines: $lines'),
      ],
    ),
  );
}
```
