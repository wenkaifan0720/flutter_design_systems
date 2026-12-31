# Resizable panels in Brutalism

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/brutal.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/brutal.md) for one view at a time.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Resize the panes

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: BrutalSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first area: at the start, or at the top.
- `second`: The second area.
- `axis`: Whether the areas are beside each other or one below the other.
- `initialFraction`: The share of the first area at the start, 0 to 1.
- `minFirst`: The least size of the first area.
- `minSecond`: The least size of the second area.
- `onChanged`: Called with the share of the first area while it changes.
- `semanticLabel`: The name of the line for a screen reader; null uses "Resize" in the user's language.
- `style`: Its style, over `BrutalThemeData.splitViewStyle`.

API: [BrutalSplitView](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
