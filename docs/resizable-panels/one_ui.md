# Resizable panels in One UI

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/one_ui.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/one_ui.md) for one view at a time.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Resize the panes

```dart
import 'package:one_design_ui/one_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: OneSplitView(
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
  const OneApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane, at the start or at the top.
- `second`: The second pane.
- `axis`: Whether the panes are side by side or one above the other.
- `fraction`: The first pane's share of the space, when your code keeps it.
- `initialFraction`: The first pane's share at the beginning.
- `onChanged`: Called with the first pane's new share as the divider moves.
- `minFirst`: The smallest size of the first pane, in logical pixels.
- `minSecond`: The smallest size of the second pane, in logical pixels.
- `semanticLabel`: The name of the divider, for a screen reader.

API: [OneSplitView](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
