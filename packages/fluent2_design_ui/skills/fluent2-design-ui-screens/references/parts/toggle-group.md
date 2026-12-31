# Toggle group: `Fluent2ToolbarToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`Fluent2SegmentedButton`](segmented-control.md) when exactly one is always on.
- [`Fluent2ToolbarGroup`](button-group.md) for actions, which don’t stay on.
- [`Fluent2CheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`Fluent2ToolbarToggleGroup<T>(…)`

- `required List<Fluent2ToolbarToggle<T>> toggles`: The toggles, in order.
- `required Set<T> selected`: The values of the selected toggles.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new selection; null disables the group.
- `required String semanticLabel`: The name for a screen reader.
- `bool multiSelectionEnabled = false`: Whether several can be selected at once.
- `bool emptySelectionAllowed = false`: Whether the selected one can be turned off again, when only one can be selected.
- `bool vertical = false`: Whether they are one below the other.

## Its pieces

`Fluent2ToolbarToggle<T>(value, …)`: A toggle of a `Fluent2ToolbarToggleGroup`.

- `T value`: The value it stands for.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `required Widget icon`: The icon.
- `required String label`: The label, shown with `showLabel`, and the name for a screen reader.
- `Widget? checkedIcon`: The icon while it is selected; when null, the filled version of a `Fluent2Icon`.
- `bool showLabel = false`: Whether the label is shown after the icon.
- `bool enabled = true`: Whether it can be used.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2ToolbarToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          Fluent2ToolbarToggle(
            'List',
            icon: Icon(Fluent2Icons.list),
            label: 'List',
          ),
          Fluent2ToolbarToggle(
            'Grid',
            icon: Icon(Fluent2Icons.grid),
            label: 'Grid',
          ),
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
