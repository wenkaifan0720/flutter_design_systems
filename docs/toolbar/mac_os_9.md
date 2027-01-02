# Toolbar in Mac OS 9

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/mac_os_9.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/mac_os_9.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/mac_os_9.md) for the title and the actions of a page.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Format a note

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

void main() => runApp(
  const MacOs9App(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The tools, from the start to the end.
- `semanticLabel`: What the tools are for, for screen readers.
- `direction`: Whether they stand side by side or one under the other.
- `overflowBuilder`: Builds the last tool when some have no room, given the places of those that are hidden.
- `framed`: Whether the strip has a background with lines of its own.

API: [MacOs9Toolbar](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Toolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
