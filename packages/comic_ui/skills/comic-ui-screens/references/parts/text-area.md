# Text area: `ComicTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ComicTextField`](text-field.md) for an answer of a few words.
- [`ComicMentions`](mentions.md) when the text should name people, dates or files.
- [`ComicCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ComicTextArea(…)`

- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `TextEditingController? controller`: The text; null creates a controller.
- `String? initialValue`: The text at the start, when there is no `controller`.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `bool enabled = true`: Whether it can be used.
- `int maxLines = 4`: The most lines it shows before it scrolls.
- `int? minLines`: The fewest lines it shows; `maxLines` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `maxLines > 0`; `minLines == null || (minLines > 0 && minLines <= maxLines)`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicTextArea(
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
