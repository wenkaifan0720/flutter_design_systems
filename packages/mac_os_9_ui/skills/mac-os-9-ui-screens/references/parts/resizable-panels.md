# Resizable panels: `MacOs9SplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showMacOs9SideSheet`](side-sheet.md) for details that come and go.
- [`MacOs9Tabs`](tabs.md) for one view at a time.

## How it is made

`MacOs9SplitView(…)`

- `required Widget first`: The area at the start or at the top.
- `required Widget second`: The other area.
- `Axis axis = Axis.horizontal`: Whether the areas are side by side (`Axis.horizontal`) or one above the other.
- `double? fraction`: The share of `first`, from 0 to 1.
- `double initialFraction = 0.5`: The share of `first` at the start, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the new share of `first` when the user moves the bar.
- `double minFirst = 40`: The smallest size of `first`.
- `double minSecond = 40`: The smallest size of `second`.
- `String? semanticLabel`: The name of the bar for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: MacOs9SplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
