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

- `actions`: Searchable action names and callbacks.
- `hintText`: Prompt in the search field.

API: [MinimalCommand](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalCommand-class.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
