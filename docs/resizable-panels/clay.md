# Resizable panels in Claymorphism

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/clay.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/clay.md) for one view at a time.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Resize the panes

```dart
import 'package:clay_ui/clay_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ClaySplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The start (or top) pane.
- `second`: The end (or bottom) pane.
- `axis`: Which way the panes lie.
- `initialFraction`: The first pane's share at first.
- `minFirst`: The first pane's least extent.
- `minSecond`: The second pane's least extent.
- `onChanged`: The first pane's share as it moves.
- `semanticLabel`: What a screen reader calls the groove.
- `style`: This view's own style, over ClayThemeData.splitViewStyle: `backgroundColor` the grip.

API: [ClaySplitView](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClaySplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
