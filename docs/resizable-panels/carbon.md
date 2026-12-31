# Resizable panels in IBM Carbon

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/carbon.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/carbon.md) for one view at a time.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Resize the panes

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: CarbonSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane, at the start or at the top.
- `second`: The second pane.
- `axis`: Whether the panes stand side by side or below each other.
- `initialFraction`: The first pane's share at first, from 0 to 1.
- `minFirst`: The least size of the first pane.
- `minSecond`: The least size of the second pane.
- `onChanged`: Called with the first pane's new share.
- `semanticLabel`: The divider's name for a screen reader; null uses a standard one.
- `style`: Its style, over `CarbonThemeData.splitViewStyle`.

API: [CarbonSplitView](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
