# Resizable panels in Nothing OS

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/nothing.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md) for one view at a time.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Resize the panes

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: NothingSplitView(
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
  const NothingApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane at the start, or at the top.
- `second`: The other pane.
- `axis`: Whether the panes are beside each other or below each other.
- `fraction`: The share of the first pane, from 0 to 1; null lets it keep its own state.
- `initialFraction`: The share of the first pane at first, if you don't give `fraction`.
- `onChanged`: Called with the new share.
- `minFirst`: The smallest size of the first pane.
- `minSecond`: The smallest size of the second pane.
- `semanticLabel`: The name of the line for a screen reader.

API: [NothingSplitView](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
