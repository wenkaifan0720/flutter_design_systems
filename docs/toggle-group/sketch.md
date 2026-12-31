# Toggle group in Sketch

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/sketch.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/sketch.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/sketch.md) for an answer in a form.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose a layout

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Sketch's toggle group is its segmented button.
      SketchSegmentedButton<String>(
        semanticLabel: 'Layout',
        expand: false,
        segments: const [
          SketchSegment(value: 'List', label: 'List'),
          SketchSegment(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `segments`: The options, in order.
- `selected`: The values of the chosen options.
- `onSelectionChanged`: Called with the chosen values after a press; null disables it.
- `multiSelectionEnabled`: Whether several options can be chosen.
- `emptySelectionAllowed`: Whether the last chosen option can be deselected.
- `expand`: Whether it fills the available width.
- `semanticLabel`: The name for a screen reader.
- `style`: The style; it overrides `SketchThemeData.segmentedStyle`.

API: [SketchSegmentedButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
