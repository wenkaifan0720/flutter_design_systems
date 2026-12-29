# Toolbar in Material 3 Expressive

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/material_expressive.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/material_expressive.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/material_expressive.md) for the title and the actions of a page.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Format a note

The bold, italic and underline keys are Expressive icon toggle buttons; the floating toolbar is one Tab stop.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveFloatingToolbar(
        semanticLabel: 'Text formatting',
        children: [
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text('B', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            semanticLabel: 'Bold',
            value: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text('I', style: TextStyle(fontStyle: FontStyle.italic)),
            ),
            semanticLabel: 'Italic',
            value: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text(
                'U',
                style: TextStyle(decoration: TextDecoration.underline),
              ),
            ),
            semanticLabel: 'Underline',
            value: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          ExpressiveTextButton(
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
  const ExpressiveApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `direction`: Along a row, or down a column.

API: [ExpressiveFloatingToolbar](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveFloatingToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
