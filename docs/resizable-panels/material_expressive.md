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

- `first`: The pane at the start, or at the top.
- `second`: The pane at the end, or at the bottom.
- `axis`: Whether the panes stand side by side or below each other.
- `fraction`: The first pane's share of the space, from 0 to 1, when you keep it yourself.
- `initialFraction`: The first pane's share at first, when `fraction` is null.
- `onChanged`: Called with the first pane's new share.
- `minFirst`: The least width of the first pane, or its least height.
- `minSecond`: The least width of the second pane, or its least height.
- `focusNode`: The divider's focus node; null creates one.
- `autofocus`: Whether the divider takes the focus when it first appears.

API: [ExpressiveResizable](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
