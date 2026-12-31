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

- `commands`: The commands.
- `hintText`: Shown while the field is empty; the platform's word for search when null.

API: [GlossCommandPalette](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter closes the palette and runs the marked one, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
