# Resizable panels in Fluent

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/fluent2.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md) for one view at a time.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Resize the panes

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: Fluent2Resizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.
- `first`: The pane at the start, or the top.
- `second`: The pane at the end, or the bottom.
- `axis`: Side by side, or one over the other.
- `initialFraction`: The first pane's share at the start.
- `minFirst`: The minimum extent of the first pane.
- `minSecond`: The minimum extent of the second pane.
- `onChanged`: Told the first pane's share as it moves.

API: [Fluent2Resizable](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Resizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
