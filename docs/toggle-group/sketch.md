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

- `segments`: The segments, in order.
- `selected`: The chosen values.
- `onSelectionChanged`: Called with the new choice; null turns the row off.
- `multiSelectionEnabled`: Whether several can be chosen.
- `emptySelectionAllowed`: Whether none may be.
- `expand`: Whether the segments share the width they are given; when their text don't fit side by side they stack whatever this says.
- `semanticLabel`: What a screen reader calls the row.
- `style`: Overrides, over `SketchThemeData.segmentedStyle`, for the chosen segment's box and every segment's text; `RawStyle.corners` gives the row's box and each segment's corners their steps (one per corner).

API: [SketchSegmentedButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
