# Menu bar in Polariscope

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/polariscope.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/polariscope.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/polariscope.md) for finding a command by its name.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Run an editing command

Arrows move along the bar and through an open menu; each item is a `PolariscopeMenuEntry` with `onPressed`, an optional `shortcut` and `isDestructiveAction`.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeMenuBar(
          menus: [
            PolariscopeMenuEntry(
              label: 'Edit',
              children: [
                PolariscopeMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                PolariscopeMenuEntry(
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
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The bar's menus: each a `PolariscopeMenuEntry` whose `children` are its items.
- `semanticLabel`: Names the bar for a screen reader.

API: [PolariscopeMenuBar](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu stands at the right, and Left and Right change places.
