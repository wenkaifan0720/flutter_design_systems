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

- `first`: The start (or top) pane.
- `second`: The other pane.
- `axis`: Which way the panes are laid out.
- `initialFraction`: Where the line starts, 0 to 1.
- `minFirst`: The first pane's least size.
- `minSecond`: The second pane's least size.
- `onChanged`: Called as the line moves.
- `semanticLabel`: What a screen reader calls the line; null: the app's localized text.
- `style`: Overrides, over `CarbonThemeData.splitViewStyle`: the line's colour and weight (`RawStyle.side`, else `RawStyle.sideColor`, for its state: hovered, dragged, focused), its grip (`RawStyle.iconColor`), its cursor and the split view's size.

API: [CarbonSplitView](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
