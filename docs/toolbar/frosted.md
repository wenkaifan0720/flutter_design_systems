# Toolbar in Frosted Glass

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/frosted.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/frosted.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/frosted.md) for the title and the actions of a page.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Format a note

The toolbar is its button group, which scrolls when it is too long for the row.

```dart
import 'package:frosted_ui/frosted_ui.dart';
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
      FrostedButtonGroup(
        semanticLabel: 'Text formatting',
        items: [
          FrostedButtonGroupItem(
            label: const Text('Bold'),
            icon: const Icon(LucideIcons.bold),
            showLabel: false,
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          FrostedButtonGroupItem(
            label: const Text('Italic'),
            icon: const Icon(LucideIcons.italic),
            showLabel: false,
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          FrostedButtonGroupItem(
            label: const Text('Underline'),
            icon: const Icon(LucideIcons.underline),
            showLabel: false,
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          FrostedButtonGroupItem(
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
  const FrostedApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: Its name for a screen reader.
- `items`: The buttons.

API: [FrostedButtonGroup](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedButtonGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
