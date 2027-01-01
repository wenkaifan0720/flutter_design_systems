# Resizable panels in Gloss

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/gloss.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/gloss.md) for one view at a time.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Resize the panes

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: GlossSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane: at the start, or on top.
- `second`: The second pane.
- `axis`: Horizontal for side by side, vertical for one above the other.
- `initialFraction`: The first pane's share at first.
- `minFirst`: The least size of the first pane.
- `minSecond`: The least size of the second pane.
- `onChanged`: Called with the first pane's new share.
- `semanticLabel`: The name of the divider for a screen reader; null uses one in the app's language.
- `style`: Its style, over `GlossThemeData.splitViewStyle`.

API: [GlossSplitView](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane is at the reading start, on the right in right-to-left text.
