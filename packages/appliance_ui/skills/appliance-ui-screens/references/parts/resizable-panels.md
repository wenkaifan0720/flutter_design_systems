# Resizable panels: `ApplianceSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showApplianceSideSheet`](side-sheet.md) for details that come and go.
- [`ApplianceTabBar`](tabs.md) for one view at a time.

## How it is made

`ApplianceSplitView(…)`

- `required Widget first`: The pane at the start or the top.
- `required Widget second`: The pane at the end or the bottom.
- `Axis axis = Axis.horizontal`: Whether the panes stand side by side or one above the other.
- `double? fraction`: The share of the first pane, from 0 to 1; null keeps it inside.
- `double initialFraction = 0.4`: The share of the first pane at first, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the new share of the first pane.
- `double minFirst = 160`: The least width or height of the first pane.
- `double minSecond = 160`: The least width or height of the second pane.
- `String? semanticLabel`: The name of the handle for a screen reader; null says "Resize" in the user's language.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ApplianceSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
