# Toggle group: `StreamlineToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`StreamlineSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`StreamlineButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`StreamlineCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`StreamlineToggleGroup<T>(…)`

- `required List<StreamlineToggleOption<T>> options`: The options, in order.
- `required Set<T> selected`: The values that are down.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new set; null disables the group.
- `bool multiSelectionEnabled = true`: Whether several can be down.
- `bool emptySelectionAllowed = true`: Whether all can be up.
- `bool expanded = false`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StreamlineToggleOption<T>(…)`: One option of a `StreamlineSegmentedButton` or a `StreamlineToggleGroup`.

- `required T value`: The value.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          StreamlineToggleOption(value: 'List', label: 'List'),
          StreamlineToggleOption(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
