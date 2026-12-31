# Toggle group: `WeToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`WeSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`WeButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`WeCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`WeToggleGroup<T>(…)`

- `required List<WeSegment<T>> options`: The options, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `bool multiSelectionEnabled = true`: Whether several can be on.
- `bool emptySelectionAllowed = true`: Whether all of them can be off.
- `bool iconsOnly = false`: Whether options with an icon show only the icon.
- `bool expand = false`: Whether they share the whole width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`WeSegment<T>(…)`: An option of a `WeSegmentedButton`.

- `required T value`: The value.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `bool enabled = true`: Whether it can be selected.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          WeSegment(value: 'List', label: 'List'),
          WeSegment(value: 'Grid', label: 'Grid'),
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
