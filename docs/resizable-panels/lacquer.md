# Resizable panels in Art Deco

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/lacquer.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/lacquer.md) for one view at a time.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Resize the panes

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: LacquerSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane at the start, or at the top.
- `second`: The pane at the end, or at the bottom.
- `axis`: Whether the panes are side by side or below each other.
- `initialFraction`: The share of the first pane at the beginning, from 0 to 1.
- `minFirst`: The least width of the first pane, or its least height.
- `minSecond`: The least width of the second pane, or its least height.
- `onChanged`: Called with the first pane's new share.
- `semanticLabel`: The name of the line for a screen reader; "Resize" in the app's language when null.

API: [LacquerSplitView](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
