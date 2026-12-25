# Menu in Streamline

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/streamline.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/streamline.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/streamline.md) for a note or a control of another kind.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose a sort order

The menu drops on an enamel plate; arrows move through the items, Enter picks one and Escape closes it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            StreamlineMenuEntry(
              label: sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => StreamlineButton(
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
  const StreamlineApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `entries`: The items: each a `StreamlineMenuEntry` with a label and `onPressed`, an optional icon, shortcut and `children` for a submenu.
- `builder`: Builds the anchor; its `RawOverlayAnchor` opens, closes and toggles the menu.
- `semanticLabel`: Names the menu for a screen reader.

API: [StreamlineMenu](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
