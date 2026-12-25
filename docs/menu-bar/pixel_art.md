# Menu bar in Pixel

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/pixel_art.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/pixel_art.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/pixel_art.md) for finding a command by its name.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Run an editing command

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class EditNote extends StatefulWidget {
  const EditNote({super.key});

  @override
  State<EditNote> createState() => _EditNoteState();
}

class _EditNoteState extends State<EditNote> {
  bool reviewed = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelMenuBar(
          menus: [
            PixelMenuBarMenu(
              label: 'Edit',
              items: [
                PixelMenuBarItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                PixelMenuBarItem(
                  label: 'Clear review',
                  onPressed: () => setState(() => reviewed = false),
                ),
              ],
            ),
          ],
        ),
        const PixelGapY(6),
        Text(reviewed ? 'Reviewed' : 'Draft'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus, each a title and its commands.
- `semanticLabel`: The bar's name, for a screen reader.

API: [PixelMenuBar](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Edit and open its menu. Move to a command, press Enter to run it or Escape to dismiss the menu.
- **Screen readers.** Read the menu name, then the commands available while it is open. The note’s status records the result.
- **Direction and type.** In RTL, inspect where the menu opens relative to Edit. Try both commands with larger text at a phone’s width.
