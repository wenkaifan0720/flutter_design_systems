# Command palette in Gloss

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/gloss.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/gloss.md) for finding an item in a list.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Find a note command

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButton(
        child: Text('Commands'),
        onPressed: () => showGlossCommandPalette(
          context,
          commands: [
            GlossCommand(
              label: Text('Review note'),
              onPressed: () => setState(() => reviewed = true),
            ),
            GlossCommand(
              label: Text('Reset note'),
              onPressed: () => setState(() => reviewed = false),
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
  const GlossApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: Searchable action names and callbacks.
- `hintText`: Prompt in the search field.

API: [GlossCommandPalette](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
