# Command palette in Streamline

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/streamline.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/streamline.md) for finding an item in a list.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Find a note command

Typing filters the commands, arrows move through them, and Enter runs one after the palette closes.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton(
        onPressed: () => showStreamlineCommandPalette(
          context,
          commands: [
            StreamlineCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            StreamlineCommand(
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
  const StreamlineApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `context`: A context under the app's navigator.
- `commands`: The commands: each a `StreamlineCommand` with a label and `onPressed`, an optional group, keywords and shortcut.
- `hintText`: The field's hint.

API: [showStreamlineCommandPalette](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/showStreamlineCommandPalette.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter runs the marked one, and Escape closes the palette. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
