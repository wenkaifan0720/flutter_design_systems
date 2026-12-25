# Menu in Studio

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/studio.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/studio.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/studio.md) for a note or a control of another kind.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Choose a sort order

Arrow to Date and press Enter to choose it.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            StudioMenuItem(
              label: Text(sort),
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            StudioButton(Text('Sort files'), onPressed: toggle),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: The commands available in the menu.
- `builder`: Builds the menu trigger.
- `semanticLabel`: Names the open menu.
- `alignEnd`: Aligns the menu to the trigger’s reading end.

API: [StudioMenu](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
