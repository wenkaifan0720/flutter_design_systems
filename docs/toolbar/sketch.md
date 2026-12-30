# Toolbar in Sketch

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/sketch.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/sketch.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/sketch.md) for the title and the actions of a page.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Format a note

The bold, italic and underline keys are Sketch icon buttons, in the accent while on (`selected`); the bar is one Tab stop.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          SketchIconButton(
            icon: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          SketchIconButton(
            icon: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          SketchIconButton(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
              textScaler: TextScaler.noScaling,
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          SketchButton(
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
  const SketchApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `direction`: Along a row, or down a column.

API: [SketchToolbar](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
