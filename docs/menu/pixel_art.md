# Menu in Pixel

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/pixel_art.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/pixel_art.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/pixel_art.md) for a note or a control of another kind.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a sort order

Arrow to Date and press Enter to choose it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            PixelMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => PixelButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const PixelGapY(6),
      PixelText('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `builder`: Draws the key that opens it; the key calls the anchor's `toggle`.
- `entries`: The rows, `PixelMenuEntry`s: a label and what a press runs (with none, the row is off), with a shortcut, a leading glyph, a check or the danger colour; `PixelMenuEntry.divider()` between groups. `checked` marks the one in force.
- `semanticLabel`: What a screen reader calls the menu.
- `style`: Overrides for the window and its rows, over the theme's `menuStyle`.

API: [PixelMenu](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
