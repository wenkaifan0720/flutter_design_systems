# Resizable panels in Civic

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/civic.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/civic.md) for one view at a time.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Resize the panes

Tab reaches the divider; the left and right arrows move it. On a phone the panes show one at a time, with a back link to the first.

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

void main() => runApp(
  const CivicApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane at the start.
- `second`: The pane at the end.
- `initialFraction`: The share of the width the first pane starts with.
- `minFirst`: The first pane’s least width.
- `minSecond`: The second pane’s least width.
- `semanticLabel`: Names the divider for a screen reader.

API: [CivicSplitView](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
