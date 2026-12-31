# Command palette in Minimal

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/minimal.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/minimal.md) for finding an item in a list.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Find a note command

With an empty query, the first Escape leaves the search field. A second Escape closes the palette and returns focus to Commands.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        child: Text('Commands'),
        onPressed: () => MinimalCommand.show(
          context,
          actions: [
            MinimalCommandItem(
              'Review note',
              onSelected: () => setState(() => reviewed = true),
            ),
            MinimalCommandItem(
              'Reset note',
              onSelected: () => setState(() => reviewed = false),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `actions`: The commands.
- `hintText`: Shown while the search field is empty; `MinimalLocalizations.commandHint` when null.

API: [MinimalCommand](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalCommand-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
