# Command palette in Pixel

A command palette finds a command by its name and runs it.

**Use it** for people who use an app every day and keep their hands on the keyboard.

**Use instead:**

- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/pixel_art.md) for showing which commands there are.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/pixel_art.md) for finding an item in a list.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Find a note command

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelButton(
        onPressed: () => showPixelCommandPalette(
          context,
          commands: [
            PixelCommand(
              label: 'Review note',
              onPressed: () => setState(() => reviewed = true),
            ),
            PixelCommand(
              label: 'Reset note',
              onPressed: () => setState(() => reviewed = false),
            ),
          ],
        ),
        child: const Text('Commands'),
      ),
      const PixelGapY(6),
      Text(reviewed ? 'Reviewed' : 'Draft'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: FindCommand()),
  ),
);
```

## Parameters

- `commands`: The commands.
- `hintText`: Shown while the field is empty; "Search" in the app's language when null.
- `emptyText`: The text when nothing matches; "No results" in the app's language when null.

API: [PixelCommandPalette](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Up and Down go through the commands, round the ends, Enter closes the palette and runs the marked one, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each command is read as the arrow keys reach it, and the number of results as it changes.
- **Direction and type.** With the keyboard on the screen the list gets lower, so that the field stays in sight.
