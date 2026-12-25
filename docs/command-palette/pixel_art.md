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

- `commands`: What can be run.
- `hintText`: What the empty field says; the kit's "Search" when null.
- `emptyText`: What it says when nothing matches.

API: [PixelCommandPalette](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelCommandPalette-class.html)

## Shared behaviour

- **Keyboard and focus.** Activate Commands and type a few letters. Use the arrows to highlight a match, Enter to run it, and Escape to return without choosing.
- **Screen readers.** Inspect the search field, matching command names and focused result. Read the note’s status after the palette closes.
- **Direction and type.** Try the open palette in RTL at phone width. At 200% text, check both the search field and the matching action.
