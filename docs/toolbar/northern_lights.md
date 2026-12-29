# Toolbar in Northern Lights

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/northern_lights.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/northern_lights.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/northern_lights.md) for the title and the actions of a page.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Format a note

Each toggle is an `AuroraIconButton` with `isSelected`. One that is on lights up.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraToolbar(
        semanticLabel: 'Text formatting',
        children: [
          AuroraIconButton.plain(
            icon: const Text('B'),
            semanticLabel: 'Bold',
            isSelected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          AuroraIconButton.plain(
            icon: const Text('I'),
            semanticLabel: 'Italic',
            isSelected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          AuroraIconButton.plain(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            isSelected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const AuroraToolbarDivider(),
          AuroraButton.text(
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
  const AuroraApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The buttons, in reading order.
- `semanticLabel`: The name of the toolbar, for a screen reader.
- `direction`: Whether the buttons are in a row or in a column.
- `overflowBuilder`: Builds a More button for the buttons that do not fit. Without it the row scrolls.
- `framed`: Whether the toolbar has a background and an outline.

API: [AuroraToolbar](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
