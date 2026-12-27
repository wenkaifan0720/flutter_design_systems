# Command palette in One UI

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/one_ui.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/one_ui.md) for finding an item in a list.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Find a note command

Type to filter the commands, move with the arrow keys and press Enter to run one. The palette closes first.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneButton(
        onPressed: () => showOneCommandPalette(
          context,
          commands: [
            OneCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            OneCommand(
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
  const OneApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `commands`: The commands. Each `OneCommand` has a label and `onPressed`, and can have a group, keywords and a shortcut.
- `hintText`: The hint in the search field.

API: [showOneCommandPalette](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/showOneCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
