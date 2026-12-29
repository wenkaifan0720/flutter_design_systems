# Menu bar in IBM Carbon

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/carbon.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/carbon.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/carbon.md) for finding a command by its name.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Run an editing command

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonMenuBar(
          menus: [
            CarbonMenuBarMenu(
              label: 'Edit',
              items: [
                CarbonMenuItem(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                CarbonMenuItem(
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
  const CarbonApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus, in order.
- `semanticLabel`: What a screen reader calls the bar.
- `style`: Overrides, over `CarbonThemeData.menuBarStyle`: the strip's fill (`RawStyle.backgroundColor`) and the rule under it (`RawStyle.side`, else `RawStyle.sideColor`); each menu's name on it, for its state (selected while its menu is open, hovered, pressed, focused): its overlay (`RawStyle.overlayColor`) and corners (`RawStyle.borderRadius`), its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its padding (`RawStyle.padding`), its height (`RawStyle.minimumSize`; never under a finger's) and its pointer (`RawStyle.mouseCursor`).
- `menuStyle`: Overrides for the menus it opens, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style` reads them.

API: [CarbonMenuBar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu stands at the right, and Left and Right change places.
