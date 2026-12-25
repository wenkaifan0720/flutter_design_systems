# Command palette in Hologram

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hologram.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hologram.md) for finding an item in a list.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Find a note command

The search field takes focus: the arrow keys move between matches, Enter runs one, Escape closes the palette.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramButton(
        onPressed: () => showHologramCommandPalette(
          context,
          commands: [
            HologramCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            HologramCommand(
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
  const HologramApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: Where it opens.
- `commands`: The commands: `HologramCommand`s, each a name, a press, and keywords and a group to find it by.
- `hintText`: The search field's hint.
- `emptyText`: What it says when nothing matches.

API: [showHologramCommandPalette](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/showHologramCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
