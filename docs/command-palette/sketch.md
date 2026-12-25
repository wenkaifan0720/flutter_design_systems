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

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
