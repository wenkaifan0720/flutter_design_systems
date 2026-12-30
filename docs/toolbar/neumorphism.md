# Toolbar in Neumorphism

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/neumorphism.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/neumorphism.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/neumorphism.md) for the title and the actions of a page.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Format a note

The bold, italic and underline keys are Neumorphic icon buttons, pressed into the wall while on (`selected`).

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          NeumorphicIconButton(
            ExcludeSemantics(
              child: Text(
                'B',
                style: TextStyle(fontWeight: FontWeight.w700),
                textScaler: TextScaler.noScaling,
              ),
            ),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          NeumorphicIconButton(
            ExcludeSemantics(
              child: Text(
                'I',
                style: TextStyle(fontStyle: FontStyle.italic),
                textScaler: TextScaler.noScaling,
              ),
            ),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          NeumorphicIconButton(
            ExcludeSemantics(
              child: Text(
                'U',
                style: TextStyle(decoration: TextDecoration.underline),
                textScaler: TextScaler.noScaling,
              ),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          NeumorphicButton(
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
  const NeumorphicApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `direction`: Along a row, or down a column.

API: [NeumorphicToolbar](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
