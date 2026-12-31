# Toolbar in Nothing OS

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/nothing.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/nothing.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/nothing.md) for the title and the actions of a page.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Format a note

Bold, Italic and Underline are icon buttons that stay on with `isSelected`.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingToolbar(
        semanticLabel: 'Text formatting',
        children: [
          NothingIconButton.plain(
            icon: const Text('B', semanticsLabel: ''),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          NothingIconButton.plain(
            icon: const Text('I', semanticsLabel: ''),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          NothingIconButton.plain(
            icon: const Text(
              'U',
              semanticsLabel: '',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const NothingToolbarDivider(),
          NothingButton.text(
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
  const NothingApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The tools.
- `semanticLabel`: The name for a screen reader.
- `direction`: Whether it is horizontal or vertical.
- `overflowBuilder`: Builds the menu for the tools that don't fit, from their numbers in `children`.
- `framed`: Whether it has a background.

API: [NothingToolbar](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
