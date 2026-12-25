# Menu in Retro Desktop

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/retro_desktop.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/retro_desktop.md) for a note or a control of another kind.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a sort order

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopMenuAnchor<String>(
          items: const [
            RetroDesktopMenuItem('Name', 'Name'),
            RetroDesktopMenuItem('Date', 'Date'),
          ],
          builder: (_, open) =>
              RetroDesktopButton(Text('Sort files'), onPressed: open),
          onSelected: (sort) => setState(() => order = sort),
        ),
        const SizedBox(height: 12),
        Text('Sort order: $order'),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `items`: Typed values and visible names.
- `builder`: Builds the trigger around the supplied open callback.
- `onSelected`: Receives the chosen sort order.

API: [RetroDesktopMenuAnchor](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopMenuAnchor-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
