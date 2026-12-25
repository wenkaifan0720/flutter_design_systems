# Command palette in Liquid Glass

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/liquid_glass.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/liquid_glass.md) for finding an item in a list.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Find a note command

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FindCommand extends StatefulWidget {
  const FindCommand({super.key});

  @override
  State<FindCommand> createState() => _FindCommandState();
}

class _FindCommandState extends State<FindCommand> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassButton(
        onPressed: () => showGlassCommandPalette(
          context,
          commands: [
            GlassCommand(
              label: 'Review note',
              onSelected: () => setState(() => reviewed = true),
            ),
            GlassCommand(
              label: 'Reset note',
              onSelected: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands, in the order they are shown when nothing is typed.
- `hintText`: Shown in the field while it is empty.
- `emptyText`: Shown when nothing answers what is typed.
- `semanticLabel`: What a screen reader calls the palette.
- `GlassCommand`: A command: its words, its icon, its shortcut, other words it is found by, and what it does.

API: [showGlassCommandPalette](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/showGlassCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
