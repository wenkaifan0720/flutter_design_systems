# Text area: `MinimalTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`MinimalTextField`](text-field.md) for an answer of a few words.
- [`MinimalMentions`](mentions.md) when the text should name people, dates or files.
- [`MinimalCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`MinimalTextArea(…)`

- `String? labelText`: The label above it.
- `Widget? label`: Custom label content, as `MinimalTextField.label`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Custom hint content, as `MinimalTextField.hint`.
- `String? helperText`: The help text under it.
- `Widget? helper`: Custom helper content, as `MinimalTextField.helper`.
- `String? errorText`: The error text under it; the border turns red.
- `Widget? error`: Custom error content, as `MinimalTextField.error`.
- `TextEditingController? controller`: The text; null creates a controller.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `int minLines = 3`: The fewest lines it shows.
- `int maxLines = 8`: The most lines it grows to; then it scrolls.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? suggestion`: How the text could go on, as `MinimalTextField.suggestion`.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `minLines > 0 && maxLines >= minLines`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTextArea(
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
