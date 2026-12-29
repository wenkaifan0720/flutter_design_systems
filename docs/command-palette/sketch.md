# Command palette in Sketch

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/sketch.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/sketch.md) for finding an item in a list.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Find a note command

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchButton(
        onPressed: () => showSketchCommandPalette(
          context,
          commands: [
            SketchCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            SketchCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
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
  const SketchApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands it searches.
- `onSelected`: A command run (after its own `SketchCommand.onPressed`).
- `hintText`: What the empty box says; null: the app's word for search.
- `emptyText`: What it says when nothing matches; null: the app's "No results".
- `autofocus`: Whether the box takes the focus once built.

API: [SketchCommandPalette](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
