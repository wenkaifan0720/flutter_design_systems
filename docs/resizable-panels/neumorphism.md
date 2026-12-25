# Resizable panels in Neumorphism

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/neumorphism.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/neumorphism.md) for one view at a time.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Resize the panes

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: NeumorphicResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The panel at the start (or the top).
- `second`: The panel at the end (or the bottom).
- `axis`: Side by side, or one over the other.
- `initialFraction`: The first panel's share at the start.
- `minSecond`: The minimum extent of the second pane.
- `onChanged`: Called with the first panel's share as it moves.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Whether the knob takes focus when it first shows.
- `minFirst`: The minimum extent of the first pane.

API: [NeumorphicResizable](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
