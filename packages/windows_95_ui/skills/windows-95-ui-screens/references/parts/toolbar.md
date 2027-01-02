# Toolbar: `Win95Toolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`Win95ButtonGroup`](button-group.md) for two to four buttons.
- [`Win95MenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`Win95AppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`Win95Toolbar(…)`

- `required List<Widget> children`: Its controls, usually `Win95ToolButton`s, with a vertical `Win95Divider` between two groups.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`Win95ToolButton`](buttons.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Win95Toolbar(
        semanticLabel: 'Text formatting',
        children: [
          Win95ToolButton(
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
            child: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Win95ToolButton(
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
            child: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          Win95ToolButton(
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
            child: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
          ),
          Win95ToolButton(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}
```
