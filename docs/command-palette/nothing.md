# Command palette in Nothing OS

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/nothing.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/nothing.md) for finding an item in a list.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Find a note command

Type to filter the commands, move with the arrow keys and press Enter to run one. The palette closes first.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingButton(
        onPressed: () => showNothingCommandPalette(
          context,
          commands: [
            NothingCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            NothingCommand(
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
  const NothingApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `commands`: The commands. Each `NothingCommand` has a label and `onPressed`, and can have a group, keywords and a shortcut.
- `hintText`: The hint in the search field.

API: [showNothingCommandPalette](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/showNothingCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
