# Text area: `NeumorphicTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`NeumorphicTextField`](text-field.md) for an answer of a few words.
- [`NeumorphicMentions`](mentions.md) when the text should name people, dates or files.
- [`NeumorphicCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`NeumorphicTextArea(…)`

- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextEditingController? controller`: The text; null creates a controller.
- `String? initialValue`: The first text, for a field without a `controller`.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `int maxLines = 4`: The number of lines it shows.
- `String? suggestion`: The whole text that the user is probably typing, or null.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when it is submitted.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `int? maxLength`: The most characters it takes; null sets no limit.

Has to be true: `maxLines >= 1`; `(maxLength ?? 1) > 0`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicTextArea(
          labelText: 'Delivery note',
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
