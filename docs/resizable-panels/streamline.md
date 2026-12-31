# Resizable panels in Streamline

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/streamline.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/streamline.md) for one view at a time.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Resize the panes

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: StreamlineSplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane at the start, or at the top.
- `second`: The pane at the end, or at the bottom.
- `axis`: Whether they are side by side (`Axis.horizontal`) or one above the other.
- `fraction`: The part of the space the first pane has, from 0 to 1; null keeps it inside.
- `initialFraction`: How much of the space the first pane has at first, when `fraction` is null.
- `onChanged`: Called with the new part as the handle moves.
- `minFirst`: The least width of the first pane, or its least height.
- `minSecond`: The least width of the second pane, or its least height.
- `semanticLabel`: The name of the handle for a screen reader.

API: [StreamlineSplitView](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
