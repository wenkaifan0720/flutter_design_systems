# Toggle group: `ApplianceToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`ApplianceSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ApplianceToolbar`](button-group.md) for actions, which don’t stay on.
- [`ApplianceCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`ApplianceToggleGroup<T>(…)`

- `required List<ApplianceToggleOption<T>> options`: The options, in order.
- `required Set<T> selected`: The values of the chosen options.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the chosen values after a press; null disables all.
- `bool multiSelectionEnabled = false`: Whether several can be chosen at once.
- `bool emptySelectionAllowed = false`: Whether the last chosen one can be deselected.
- `String? semanticLabel`: The strip's name for a screen reader.

## Its pieces

`ApplianceToggleOption<T>(…)`: An option of an `ApplianceToggleGroup`.

- `required T value`: The value it stands for.
- `required Widget label`: Its label: a `Text` or any widget.
- `Widget? icon`: An icon before the label.
- `bool showLabel = true`: Whether the label shows, and not only the icon.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          ApplianceToggleOption(value: 'List', label: Text('List')),
          ApplianceToggleOption(value: 'Grid', label: Text('Grid')),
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
