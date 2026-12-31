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

- `first`: The pane at the start, or at the top.
- `second`: The pane at the end, or at the bottom.
- `axis`: Whether the panes are beside or below each other.
- `initialFraction`: How much of the space `first` has at the start, from 0 to 1.
- `minSecond`: The smallest width of `first` and of `second`, or their smallest heights.
- `onChanged`: Called with how much of the space `first` has.
- `focusNode`: The focus node of the knob; null creates one.
- `autofocus`: Whether the knob takes the focus when it first appears.
- `minFirst`: The smallest width of `first` and of `second`, or their smallest heights.

API: [NeumorphicResizable](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
