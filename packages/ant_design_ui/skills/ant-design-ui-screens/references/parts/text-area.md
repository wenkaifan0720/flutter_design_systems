# Text area: `AntInput`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`AntMentions`](mentions.md) when the text should name people, dates or files.
- [`AntCodeBlock`](code-block.md) for code to read or copy.

## How it is made

With the constructors and parameters on the page [Text field](text-field.md): it is the same component.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntInput(
          labelText: 'Delivery note',
          hintText: 'Where to leave the parcel',
          minLines: 2,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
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
