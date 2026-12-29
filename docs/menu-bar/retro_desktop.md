# Menu bar in Retro Desktop

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/retro_desktop.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/retro_desktop.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/retro_desktop.md) for finding a command by its name.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Run an editing command

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopMenuBar(
            menus: [
              RawMenuEntry(
                label: 'Edit',
                children: [
                  RawMenuEntry(
                    label: 'Mark reviewed',
                    onPressed: () => setState(() => reviewed = true),
                  ),
                  RawMenuEntry(
                    label: 'Clear review',
                    onPressed: () => setState(() => reviewed = false),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(reviewed ? 'Reviewed' : 'Draft'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: Top-level menus and their ordered commands.

API: [RetroDesktopMenuBar](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu stands at the right, and Left and Right change places.
