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

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
