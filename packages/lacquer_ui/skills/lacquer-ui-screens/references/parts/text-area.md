# Text area: `LacquerTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`LacquerTextField`](text-field.md) for an answer of a few words.
- [`LacquerMentions`](mentions.md) when the text should name people, dates or files.
- [`LacquerCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`LacquerTextArea(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `int minLines = 3`: The least number of lines it is high.
- `int? maxLines`: The most lines before it scrolls; null has no limit.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.

Has to be true: `minLines > 0`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTextArea(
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
