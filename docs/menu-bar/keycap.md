# Menu bar in Keycap

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/keycap.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/keycap.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/keycap.md) for finding a command by its name.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Run an editing command

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapMenuBar(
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
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus, in order, each with its rows as `children`.

API: [KeycapMenuBar](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu stands at the right, and Left and Right change places.
