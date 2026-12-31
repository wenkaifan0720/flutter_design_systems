# Resizable panels in Keycap

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/keycap.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/keycap.md) for one view at a time.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Resize the panes

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: KeycapSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane at the start, or at the top.
- `second`: The other pane.
- `axis`: Whether they are side by side (`Axis.horizontal`) or one above the other.
- `initialFraction`: The share of the space that the first pane has at first, from 0 to 1.
- `minFirst`: The smallest width of the first pane, or its smallest height.
- `minSecond`: The smallest width of the second pane, or its smallest height.
- `onChanged`: Called with the new share of the first pane while the line moves.
- `semanticLabel`: The name of the line for a screen reader; null uses a text in the user's language.

API: [KeycapSplitView](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
