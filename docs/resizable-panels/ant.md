# Resizable panels in Ant Design

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/ant.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/ant.md) for one view at a time.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Resize the panes

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: AntSplitter(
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
  const AntApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane before the line.
- `second`: The pane after it.
- `axis`: Beside one another, or one over the other.
- `fraction`: How much of the room the first has, from 0 to 1; its own state when null.
- `initialFraction`: How much it has at first, where `fraction` is null.
- `onChanged`: Called with the first pane's share while the line is dragged.
- `minFirst`: The least width or height of the first.
- `minSecond`: The least width or height of the second.
- `semanticLabel`: What a screen reader calls the line.

API: [AntSplitter](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSplitter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
