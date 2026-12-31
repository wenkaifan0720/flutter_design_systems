# Select: `NeumorphicSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`NeumorphicRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`NeumorphicCombobox`](combobox.md) for a list long enough to search.
- [`NeumorphicMultiSelect`](multi-select.md) for several answers.

## How it is made

`NeumorphicSelect<T>(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required List<NeumorphicMenuItem<T>> options`: The options, in order.
- `T? value`: The chosen value; null shows `hintText`.
- `ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.

## Its pieces

`NeumorphicMenuItem<T>(value, …)`: An option of a menu or a select, or a line between two of them.

- `T value`: The value it stands for.
- `required Widget? label`: The label.
- `Widget? icon`: An icon before the label.
- `Widget? note`: A second text below the label.
- `bool enabled = true`: Whether it can be chosen.
- `bool selected = false`: Whether it is marked as the chosen one.
- `bool danger = false`: Whether it destroys something, such as deleting.

`NeumorphicMenuItem<T>.divider(…)`: A line between two options. Without `value`, `label`, `icon`, `note`, `enabled`, `selected`, `danger`.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            NeumorphicMenuItem('A4', label: Text('A4')),
            NeumorphicMenuItem('A5', label: Text('A5')),
            NeumorphicMenuItem('Letter', label: Text('Letter')),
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
