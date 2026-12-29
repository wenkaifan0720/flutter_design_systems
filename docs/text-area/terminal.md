# Text area in Terminal

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/terminal.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/terminal.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/terminal.md) for code to read or copy.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Write a note

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTextField(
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
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `labelText`: Name that stays with the note.
- `onChanged`: Recounts the lines when the note changes.
- `lines`: Height of the editing area in lines.

API: [TermTextField](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
