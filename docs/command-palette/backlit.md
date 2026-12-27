# Command palette in Backlit

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/backlit.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/backlit.md) for finding an item in a list.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Find a note command

Typing filters the commands, arrows move through them, and Enter runs one after the palette has closed.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitButton(
        onPressed: () => showBacklitCommandPalette(
          context,
          commands: [
            BacklitCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            BacklitCommand(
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
  const BacklitApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `commands`: The commands: each a `BacklitCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `hintText`: The field's hint.

API: [showBacklitCommandPalette](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/showBacklitCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
