# Toolbar in Polariscope

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/polariscope.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/polariscope.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/polariscope.md) for the title and the actions of a page.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Format a note

The toggles are icon keys with `selected`: a key that is on has its face printed.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeToolbar(
        semanticLabel: 'Text formatting',
        children: [
          PolariscopeIconButton(
            icon: const Text('B'),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          PolariscopeIconButton(
            icon: const Text('I'),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          PolariscopeIconButton(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const PolariscopeToolbarDivider(),
          PolariscopeButton(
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
  const PolariscopeApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The buttons and other controls, in order, with a `PolariscopeToolbarDivider` between groups.
- `semanticLabel`: The name for a screen reader.
- `direction`: Whether it is a row or a column.
- `overflowBuilder`: Builds the menu for the buttons without space, given their indexes in `children`; null lets the toolbar scroll.
- `framed`: Whether it has a background.

API: [PolariscopeToolbar](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
