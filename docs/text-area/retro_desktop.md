# Text area in Retro Desktop

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/retro_desktop.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/retro_desktop.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/retro_desktop.md) for code to read or copy.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Write a note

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `labelText`: Name that stays with the note.
- `onChanged`: Recounts the lines when the note changes.
- `lines`: Height of the editing area in lines.

API: [RetroDesktopTextArea](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTextArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
