# Toggle group in IBM Carbon

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/carbon.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/carbon.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md) for an answer in a form.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a layout

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonSegmentedButton<String>(
        semanticLabel: 'Layout',
        expand: false,
        segments: const [
          CarbonSegment(value: 'List', label: 'List'),
          CarbonSegment(value: 'Grid', label: 'Grid'),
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
  const CarbonApp(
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
- `style`: Overrides, over `CarbonThemeData.segmentedStyle`.

API: [CarbonSegmentedButton](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
