# Toolbar in Claymorphism

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/clay.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/clay.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/clay.md) for the title and the actions of a page.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Format a note

Claymorphism's toolbar is its button group: one slab of keys that scrolls along itself when too long for the row.

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      ClayButtonGroup(
        semanticLabel: 'Text formatting',
        iconsOnly: true,
        items: [
          ClayButtonGroupItem(
            label: const Text('Bold'),
            icon: const Icon(LucideIcons.bold),
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          ClayButtonGroupItem(
            label: const Text('Italic'),
            icon: const Icon(LucideIcons.italic),
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          ClayButtonGroupItem(
            label: const Text('Underline'),
            icon: const Icon(LucideIcons.underline),
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          ClayButtonGroupItem(
            label: const Text('Clear formatting'),
            onPressed: () => setState(() => bold = italic = underline = false),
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
  const ClayApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the toolbar for assistive technology.
- `iconsOnly`: Keys show their glyphs only; their labels become the screen reader's names.
- `items`: Bold, Italic and Underline keys that stay pressed into the slab while `selected`, and Clear formatting.

API: [ClayButtonGroup](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
