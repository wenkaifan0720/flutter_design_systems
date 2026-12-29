# Menu in HyperOS

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hyper.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/hyper.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hyper.md) for a note or a control of another kind.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Choose a sort order

The button turns into its menu and back. Move through the items with the arrow keys, press Enter to choose one and Escape to close the menu.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';
  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HyperMenu(
          semanticLabel: 'Sort files',
          entries: [
            for (final sort in ['Name', 'Date'])
              HyperMenuEntry(
                label: sort,
                checked: order == sort,
                onPressed: () => setState(() => order = sort),
              ),
          ],
          builder: (_, anchor) => HyperButton(
            onPressed: anchor.toggle,
            child: const Text('Sort files'),
          ),
        ),
        const SizedBox(height: 12),
        Text('Sort order: $order'),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `entries`: The items. Each `HyperMenuEntry` has a label and `onPressed`, and can have an icon, a shortcut or `children` for a submenu. `checked` marks the one in force.
- `builder`: Builds the button that opens the menu. It is given a `RawOverlayAnchor` to open and close the menu with.
- `semanticLabel`: The name of the menu, for a screen reader.
- `style`: The feel for this menu: `corners` is how round it is, `lift` how strong its shadow is, and `glass` changes it over a picture.

API: [HyperMenu](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
