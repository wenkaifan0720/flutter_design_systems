# Command palette in Studio

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/studio.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/studio.md) for finding an item in a list.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Find a note command

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioButton(
        Text('Commands'),
        onPressed: () => showStudioCommandPalette(
          context,
          commands: [
            StudioCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            StudioCommand(
              label: 'Reset note',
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
  const StudioApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands, in order.
- `hint`: The text in the empty search field; null uses `StudioLocalizations.commandPaletteHintText`, "Type a command or search".

API: [StudioCommandPalette](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter closes the palette and runs the marked one, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
