# Text area: `PixelTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`PixelMentions`](mentions.md) when the text should name people, dates or files.
- [`PixelCodeBlock`](code-block.md) for code to read or copy.

## How it is made

With the constructors and parameters on the page [Text field](text-field.md): it is the same component.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelTextField(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          onChanged: (note) => setState(
            () => lines = note.isEmpty ? 0 : note.split('\n').length,
          ),
        ),
        const PixelGapY(6),
        PixelText('Lines: $lines'),
      ],
    ),
  );
}
```
