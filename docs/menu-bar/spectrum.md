# Menu bar in Adobe Spectrum

A menu bar holds all the commands of an app in a row of named menus.

**Use it** on a desktop, for an app with many commands, such as an editor.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/spectrum.md) for the commands of one thing.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/spectrum.md) for the few tools people need all the time.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/spectrum.md) for finding a command by its name.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Run an editing command

The arrow keys move along the bar and through an open menu.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMenuBar(
          menus: [
            SpectrumMenuEntry(
              label: 'Edit',
              children: [
                SpectrumMenuEntry(
                  label: 'Mark reviewed',
                  onPressed: () => setState(() => reviewed = true),
                ),
                SpectrumMenuEntry(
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
  const SpectrumApp(
    home: Center(child: EditNote()),
  ),
);
```

## Parameters

- `menus`: The menus. Each is a `SpectrumMenuEntry` whose `children` are its items; an item can have a `shortcut` or `isDestructiveAction`.
- `semanticLabel`: The name of the bar, for a screen reader.

API: [SpectrumMenuBar](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumMenuBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop. Left and Right go along it, and Down, Enter or Space opens a menu. In a menu Up and Down go through the commands, a letter goes to the next that begins with it, Right opens a menu inside it or the next one, and Escape closes it.
- **Screen readers.** The bar, its menus and their commands are read by their names.
- **Direction and type.** In right-to-left text the first menu stands at the right, and Left and Right change places.
