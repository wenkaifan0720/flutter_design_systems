# Toggle group: `CivicToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`CivicSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`CivicButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`CivicCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`CivicToggleGroup<T>(…)`

- `required List<CivicSegment<T>> segments`: The options, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `bool isQuestion = false`: Whether the label is larger, for a question that isn't one of several fields in a form.
- `bool emptySelectionAllowed = true`: Whether all of them can be off.

## Its pieces

`CivicSegment<T>(…)`: An option of a `CivicToggleGroup` or a `CivicSegmentedControl`.

- `required T value`: The value it stands for.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.
- `String? semanticLabel`: The name for a screen reader; `label` when null.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicToggleGroup<String>(
        labelText: 'Layout',
        segments: const [
          CivicSegment(value: 'List', label: 'List'),
          CivicSegment(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        emptySelectionAllowed: false,
        // One layout at a time: the option just turned on replaces the other.
        onSelectionChanged: (next) => setState(() {
          final added = next.difference(layout);
          if (added.isNotEmpty) layout = added;
        }),
      ),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
