# Text area: `FrostedTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`FrostedTextField`](text-field.md) for an answer of a few words.
- [`FrostedMentions`](mentions.md) when the text should name people, dates or files.
- [`FrostedCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`FrostedTextArea(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? value`: The text, when your app keeps it.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `String? hintText`: The hint in the empty field.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below the field.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below the field, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `int? maxLength`: The greatest number of characters.
- `int minLines = 3`: How many lines it has when it is empty.
- `int maxLines = 8`: How many lines it has at most, before it scrolls.
- `String? suggestion`: The whole text with a suggestion for how it goes on, which is grey after the cursor; null for none.

Has to be true: `labelText != null || label != null`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedTextArea(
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
