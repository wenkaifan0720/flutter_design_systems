# Select: `HyperSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`HyperRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`HyperCombobox`](combobox.md) for a list long enough to search.
- [`HyperTagInput`](multi-select.md) for several answers.

## How it is made

`HyperSelect<T>(…)`

- `required List<HyperSelectItem<T>> items`: The options in their order.
- `required T? value`: The chosen value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `HyperStyle? menuStyle`: The style of the menu, over `HyperThemeData.menuStyle`.

## Its pieces

`HyperSelectItem<T>(…)`: An option of a `HyperSelect`.

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});
  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HyperSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            HyperSelectItem(value: 'A4', label: 'A4'),
            HyperSelectItem(value: 'A5', label: 'A5'),
            HyperSelectItem(value: 'Letter', label: 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}
```
