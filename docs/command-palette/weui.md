# Command palette in WeUI

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/weui.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/weui.md) for finding an item in a list.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Find a note command

Type to filter the commands, move with the arrow keys and press Enter to run one. The palette closes first.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeButton(
        onPressed: () => showWeCommandPalette(
          context,
          commands: [
            WeCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            WeCommand(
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
  const WeApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `commands`: The commands: each a `WeCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `hintText`: The field's hint.

API: [showWeCommandPalette](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/showWeCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
