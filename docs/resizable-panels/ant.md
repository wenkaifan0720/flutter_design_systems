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
- `second`: The pane after the line.
- `axis`: Whether the panes are beside each other or one above the other.
- `fraction`: The share of the first pane, from 0 to 1.
- `initialFraction`: The share of the first pane at the start, when `fraction` is null.
- `onChanged`: Called with the new share of the first pane while the line is dragged.
- `minFirst`: The smallest width or height of the first pane.
- `minSecond`: The smallest width or height of the second pane.
- `semanticLabel`: The name of the line for a screen reader.

API: [AntSplitter](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSplitter-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
