# Resizable panels: `HologramSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showHologramSideSheet`](side-sheet.md) for details that come and go.
- [`HologramTabs`](tabs.md) for one view at a time.

## How it is made

`HologramSplitView(…)`

- `required Widget first`: The first area, at the start or at the top.
- `required Widget second`: The second area.
- `Axis axis = Axis.horizontal`: Whether they are side by side or one above the other.
- `double? fraction`: The share of the first area, when the app remembers it; null leaves it to the component.
- `double initialFraction = 0.5`: The share of the first area at first, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the share while the line moves.
- `double minFirst = 0`: The smallest size of the first area.
- `double minSecond = 0`: The smallest size of the second area.
- `String? semanticLabel`: The name for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: HologramSplitView(
        semanticLabel: 'Pane divider',
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
