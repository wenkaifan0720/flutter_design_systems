# Toggle group: `SketchSegmentedButton`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`SketchButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`SketchCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`SketchSegmentedButton<T>(…)`

- `required List<SketchSegment<T>> segments`: The options, in order.
- `required Set<T> selected`: The values of the chosen options.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the chosen values after a press; null disables it.
- `bool multiSelectionEnabled = false`: Whether several options can be chosen.
- `bool emptySelectionAllowed = false`: Whether the last chosen option can be deselected.
- `bool expand = true`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `segments.length >= 2`.

## Its pieces

`SketchSegment<T>(…)`: One option of a `SketchSegmentedButton` or a `SketchTabBar`.

- `required T value`: The value it stands for.
- `required String label`: Its text.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: A small widget after the label, such as a `SketchBadge` with a number.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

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
```
