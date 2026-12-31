# Toggle group: `NeumorphicToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`NeumorphicSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`NeumorphicButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`NeumorphicCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`NeumorphicToggleGroup<T>(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<NeumorphicButtonSegment<T>> items`: The options, in order.
- `required Set<T> selected`: The values that are on.
- `ValueChanged<Set<T>>? onChanged`: Called with the values that are now on; null disables all.
- `bool multiple = true`: Whether several can be on.
- `bool allowEmpty = true`: Whether the last one that is on can be turned off, with `multiple` false.

## Its pieces

`NeumorphicButtonSegment<T>(value, …)`: A button of a `NeumorphicSegmentedButton`.

- `T value`: Its value.
- `required Widget label`: Its label.
- `Widget? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicToggleGroup<String>(
        semanticLabel: 'Layout',
        items: const [
          NeumorphicButtonSegment('List', label: Text('List')),
          NeumorphicButtonSegment('Grid', label: Text('Grid')),
        ],
        multiple: false,
        allowEmpty: false,
        selected: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
