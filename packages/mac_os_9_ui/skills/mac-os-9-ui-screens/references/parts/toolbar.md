# Toolbar: `MacOs9Toolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`MacOs9ButtonGroup`](button-group.md) for two to four buttons.
- [`MacOs9MenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`MacOs9AppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`MacOs9Toolbar(…)`

- `required List<Widget> children`: The tools, from the start to the end.
- `String? semanticLabel`: What the tools are for, for screen readers.
- `Axis direction = Axis.horizontal`: Whether they stand side by side or one under the other.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds the last tool when some have no room, given the places of those that are hidden.
- `bool framed = true`: Whether the strip has a background with lines of its own.

Used with it: [`MacOs9BevelButton`](buttons.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Toolbar(
        semanticLabel: 'Text formatting',
        children: [
          MacOs9BevelButton(
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
            child: const Text('B'),
          ),
          MacOs9BevelButton(
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
            child: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          MacOs9BevelButton(
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
            child: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
          ),
          MacOs9BevelButton(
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
