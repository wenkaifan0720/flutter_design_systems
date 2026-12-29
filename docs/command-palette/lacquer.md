# Command palette in Art Deco

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/lacquer.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/lacquer.md) for finding an item in a list.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Find a note command

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton(
        onPressed: () => showLacquerCommandPalette(
          context,
          commands: [
            LacquerCommand(
              label: Text('Review note'),
              onPressed: () => setState(() => reviewed = true),
            ),
            LacquerCommand(
              label: Text('Reset note'),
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
  const LacquerApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands it searches.
- `onSelected`: A command run (after its own `LacquerCommand.onPressed`).
- `hintText`: What the empty field says; null: "Search".
- `empty`: The widget shown when there are no results.
- `autofocus`: Whether the field takes the focus once built.

API: [LacquerCommandPalette](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
