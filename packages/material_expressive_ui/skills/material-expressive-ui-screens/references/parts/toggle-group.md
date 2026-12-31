# Toggle group: `ExpressiveToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`ExpressiveSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ExpressiveButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`ExpressiveCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`ExpressiveToggleGroup<T>(…)`

- `required List<ExpressiveButtonSegment<T>> segments`: The options, in order.
- `required T? value`: The selected value.
- `required ValueChanged<T>? onChanged`: Called with the new value.
- `String? label`: The name for a screen reader.
- `ExpressiveToggleButtonKind kind = ExpressiveToggleButtonKind.filled`: The kind of its buttons.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size.
- `bool showLabels = true`: Whether to show the labels.
- `bool selectFollowsFocus = false`: Whether Home and End choose the option they move to.

`ExpressiveToggleGroup<T>.multiple(…)`: A group in which any number of `segments` can be on. Also takes `required Set<T> values`. Without `value`, `selectFollowsFocus`.

## Its pieces

`ExpressiveButtonSegment<T>(value, label, …)`: One option of an `ExpressiveSegmentedButton`.

- `T value`: The value it stands for.
- `Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveToggleButtonKind`: `filled`, `elevated`, `tonal`, `outlined`

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExpressiveToggleGroup<String>(
        label: 'Layout',
        segments: const [
          ExpressiveButtonSegment('List', Text('List')),
          ExpressiveButtonSegment('Grid', Text('Grid')),
        ],
        value: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}
```
