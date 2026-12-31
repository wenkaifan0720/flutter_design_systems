# Text area: `RetroDesktopTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`RetroDesktopTextField`](text-field.md) for an answer of a few words.
- [`RetroDesktopMentions`](mentions.md) when the text should name people, dates or files.
- [`RetroDesktopCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`RetroDesktopTextArea(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `String? initialValue`: The first text, for a field without a `controller`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `int lines = 4`: The number of lines.
- `int? maxLines`: The number of lines it grows to before it scrolls; null keeps it at `lines`.
- `String? suggestion`: The whole text as it could go on; what is still missing is shown after the caret, in grey.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `ValueChanged<String>? onChanged`: Called with the new text.

Has to be true: `lines > 1`; `maxLines == null || maxLines >= lines`.

Used with it: [`RetroDesktopSurface`](page.md).

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopTextArea(
            labelText: 'Delivery note',
            lines: 3,
            onChanged: (note) => setState(
              () => lines = note.isEmpty ? 0 : note.split('\n').length,
            ),
          ),
          const SizedBox(height: 12),
          Text('Lines: $lines'),
        ],
      ),
    ),
  );
}
```
