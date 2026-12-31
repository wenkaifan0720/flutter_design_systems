# Toggle group: `CarbonSegmentedButton`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`CarbonButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`CarbonCheckboxOptions`](checkbox-group.md) for an answer in a form.

## How it is made

`CarbonSegmentedButton<T>(…)`

- `required List<CarbonSegment<T>> segments`: The segments, at least two.
- `required Set<T> selected`: The values of the selected segments.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values selected after a press; null disables it.
- `bool multiSelectionEnabled = false`: Whether more than one can be selected.
- `bool emptySelectionAllowed = false`: Whether the last one can be deselected.
- `bool expand = true`: Whether it fills the width; otherwise it is as wide as its labels.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `segments.length >= 2`.

## Its pieces

`CarbonSegment<T>(…)`: A segment of a `CarbonSegmentedButton` or a tab of a `CarbonTabBar`.

- `required T value`: What it stands for.
- `required String label`: Its label.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: Something after the label, such as a `CarbonBadge`.
- `String? semanticLabel`: The name for a screen reader, such as "Open, 4 tasks"; null uses the label.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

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
```
