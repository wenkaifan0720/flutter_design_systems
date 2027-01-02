# Resizable panels: `Win95SplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showWin95SideSheet`](side-sheet.md) for details that come and go.
- [`Win95Tabs`](tabs.md) for one view at a time.

## How it is made

`Win95SplitView(…)`

- `required Widget first`: The area at the start or at the top.
- `required Widget second`: The other area.
- `Axis axis = Axis.horizontal`: Whether the areas are side by side (`Axis.horizontal`) or one above the other.
- `double? fraction`: The share of `first`, from 0 to 1.
- `double initialFraction = 0.5`: The share of `first` at the start, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the new share of `first` when the user moves the gap.
- `double minFirst = 40`: The smallest size of `first`.
- `double minSecond = 40`: The smallest size of `second`.
- `String? semanticLabel`: The name of the gap for a screen reader.

Used with it: [`Win95List`](grouped-list.md), [`Win95ListTile`](list-row.md).

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: Win95SplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Win95List(children: [Win95ListTile(title: Text('Files'))]),
        second: Win95List(children: [Win95ListTile(title: Text('Notes'))]),
      ),
    ),
  );
}
```
