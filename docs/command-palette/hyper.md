# Command palette in HyperOS

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hyper.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hyper.md) for finding an item in a list.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Find a note command

Type to filter the commands, move with the arrow keys and press Enter to run one. The palette closes first.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButton(
        onPressed: () => showHyperCommandPalette(
          context,
          commands: [
            HyperCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            HyperCommand(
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
  const HyperApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `commands`: The commands. Each `HyperCommand` has a label and `onPressed`, and can have a group, keywords and a shortcut.
- `hintText`: The hint in the search field.
- `style`: The feel for this palette: `corners` is how round it is, and `glass` changes it over a picture.

API: [showHyperCommandPalette](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/showHyperCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
