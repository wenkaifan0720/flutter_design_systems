# Toggle group: `MinimalToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`MinimalSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`MinimalButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`MinimalCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`MinimalToggleGroup<T>(…)`

- `required List<MinimalToggleItem<T>> items`: The buttons.
- `required Set<T> selected`: The values that are on.
- `ValueChanged<Set<T>>? onSelectionChanged`: Called with the values that are on after a press; null disables it.
- `bool multiSelectionEnabled = false`: Whether more than one can be on.
- `bool emptySelectionAllowed = false`: Whether the last one can be switched off.
- `String? semanticLabel`: The name for a screen reader.
- `bool small = false`: Whether it is 28 high instead of 32.
- `bool outlined = true`: Whether it has a frame.

## Its pieces

`MinimalToggleItem<T>(value, …)`: A button of a `MinimalToggleGroup`.

- `T value`: Its value.
- `Widget? label`: The label.
- `Widget? icon`: An icon, before the label or alone.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `bool enabled = true`: Whether it can be used.

Has to be true: `label != null || icon != null`.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalToggleGroup<String>(
        semanticLabel: 'Layout',
        items: const [
          MinimalToggleItem('List', label: Text('List')),
          MinimalToggleItem('Grid', label: Text('Grid')),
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
