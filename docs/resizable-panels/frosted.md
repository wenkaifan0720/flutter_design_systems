# Resizable panels in Frosted Glass

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/frosted.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/frosted.md) for one view at a time.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Resize the panes

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: FrostedResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane on the reading-start side.
- `second`: The pane beyond the divider.
- `fraction`: Controls the fraction of the extent given to the first pane.
- `initialFraction`: Sets the first pane’s starting fraction when uncontrolled.
- `onChanged`: Receives the new split fraction.
- `minFirst`: The minimum extent of the first pane.
- `minSecond`: The minimum extent of the second pane.

API: [FrostedResizable](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
