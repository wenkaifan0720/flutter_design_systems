# Toggle group: `GlossToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`GlossSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`GlossButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`GlossCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`GlossToggleGroup<T>(…)`

- `required List<GlossToggle<T>> toggles`: The toggles, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new set of values; null disables the group.
- `bool multiSelectionEnabled = true`: Whether several can be on; false allows one.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `bool iconsOnly = false`: Whether only icons show.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`GlossToggle<T>(…)`: One choice of a `GlossToggleGroup`.

- `required T value`: What choosing it means.
- `required Widget label`: The label.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? icon`: An icon; an `Icon` takes the toggle's size and colour.
- `bool enabled = true`: Whether it can be used.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          GlossToggle(value: 'List', label: Text('List')),
          GlossToggle(value: 'Grid', label: Text('Grid')),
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
