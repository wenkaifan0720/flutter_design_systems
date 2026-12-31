# Toggle group: `BrutalToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`BrutalSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`BrutalButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`BrutalCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`BrutalToggleGroup<T>(…)`

- `required List<T> options`: The values, from the start to the end.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new values when a button is pressed; null disables the strip.
- `required String Function(T) labelOf`: The label of a value, or its name for a screen reader with `iconOf`.
- `Widget Function(T)? iconOf`: The icon of a value, shown instead of its label; null shows the labels.
- `bool multiSelectionEnabled = true`: Whether several values can be on.
- `bool emptySelectionAllowed = true`: Whether all values can be off.
- `String? semanticLabel`: The name for a screen reader.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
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
