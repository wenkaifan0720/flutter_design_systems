# Toggle group: `LacquerToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`LacquerSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`LacquerButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`LacquerCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`LacquerToggleGroup<T>(…)`

- `required List<LacquerToggle<T>> toggles`: The toggles, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `bool multiSelectionEnabled = true`: Whether several can be on; false allows one.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `bool iconsOnly = false`: Whether toggles with an icon show only the icon.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`LacquerToggle<T>(…)`: One choice of a `LacquerToggleGroup`.

- `required T value`: The value it stands for.
- `required Widget label`: Its label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be used.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          LacquerToggle(value: 'List', label: Text('List')),
          LacquerToggle(value: 'Grid', label: Text('Grid')),
        ],
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
