# Resizable panels in Material 3 Expressive

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/material_expressive.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material_expressive.md) for one view at a time.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Resize the panes

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ExpressiveResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The start (or top) pane.
- `second`: The end (or bottom) pane.
- `axis`: Side by side (Axis.horizontal) or stacked.
- `fraction`: The first pane's share of the space, when the parent holds it.
- `initialFraction`: The first pane's share to start with, when fraction is null.
- `onChanged`: Each new share.
- `minFirst`: The minimum extent of the first pane.
- `minSecond`: The minimum extent of the second pane.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Whether the drag handle takes focus when first built.

API: [ExpressiveResizable](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
