# Menu in Adobe Spectrum

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/spectrum.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/spectrum.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/spectrum.md) for a note or a control of another kind.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Choose a sort order

Move through the items with the arrow keys, press Enter to choose one and Escape to close the menu.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            SpectrumMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => SpectrumButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `entries`: The items. Each `SpectrumMenuEntry` has a label and `onPressed`, and can have an icon, a shortcut or `children` for a submenu. `checked` marks the one in force.
- `builder`: Builds the button that opens the menu. It is given a `RawOverlayAnchor` to open and close the menu with.
- `semanticLabel`: The name of the menu, for a screen reader.

API: [SpectrumMenu](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, a letter goes to the next command that begins with it, Enter runs one, and Escape closes the menu. The focus goes back to the button.
- **Screen readers.** Each command is read with its words. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
