# Resizable panels: `CivicSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showCivicSideSheet`](side-sheet.md) for details that come and go.
- [`CivicTabBar`](tabs.md) for one view at a time.

## How it is made

`CivicSplitView(…)`

- `required Widget first`: The pane at the start or at the top.
- `required Widget second`: The pane at the end or at the bottom.
- `Axis axis = Axis.horizontal`: Whether they are side by side or one below the other.
- `double? fraction`: The size of `first`, as a fraction of the space; when null, the component keeps it itself, from `initialFraction`.
- `double initialFraction = 0.5`: The size of `first` at the beginning, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the new size of `first`, as a fraction.
- `double minFirst = 0`: The least width of `first`, or its height.
- `double minSecond = 0`: The least width of `second`, or its height.
- `String? semanticLabel`: The name of the line for a screen reader; "Resize panes" in the app's language when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool showSecond = false`: Whether `second` is shown when there is only space for one.
- `VoidCallback? onBack`: Called by the link back above `second`; set `showSecond` to false here.
- `String? backLabel`: The label of the link back; "Back" in the app's language when null.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:civic_ui/civic_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 140,
    child: CivicSplitView(
      semanticLabel: 'Files and Notes',
      minFirst: 120,
      minSecond: 120,
      first: const Padding(padding: EdgeInsets.all(16), child: Text('Files')),
      second: const Padding(padding: EdgeInsets.all(16), child: Text('Notes')),
    ),
  );
}
```
