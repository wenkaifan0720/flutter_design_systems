# Toggle group: `PolariscopeToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`PolariscopeSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`PolariscopeButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`PolariscopeCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`PolariscopeToggleGroup<T>(…)`

- `required List<PolariscopeToggleOption<T>> options`: The options, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `bool multiSelectionEnabled = true`: Whether several can be on; false allows one.
- `bool emptySelectionAllowed = true`: Whether all of them can be off.
- `bool iconsOnly = false`: Whether options with an icon show only the icon.
- `bool expanded = false`: Whether it fills the available width; when false, every button is as wide as the longest label needs.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PolariscopeToggleOption<T>(…)`: An option of a `PolariscopeSegmentedButton`.

- `required T value`: The value that choosing it gives.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          PolariscopeToggleOption(value: 'List', label: 'List'),
          PolariscopeToggleOption(value: 'Grid', label: 'Grid'),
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
