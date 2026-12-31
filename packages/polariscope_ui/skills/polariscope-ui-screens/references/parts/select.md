# Select: `PolariscopeSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`PolariscopeRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`PolariscopeCombobox`](combobox.md) for a list long enough to search.
- [`PolariscopeTagInput`](multi-select.md) for several answers.

## How it is made

`PolariscopeSelect<T>(…)`

- `required List<PolariscopeSelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? label`: The label above it.
- `String? hintText`: Shown while nothing is selected.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `PolariscopeStyle? menuStyle`: The style of its list, over `PolariscopeThemeData.menuStyle`.

## Its pieces

`PolariscopeSelectItem<T>(…)`: An option of a `PolariscopeSelect`.

- `required T value`: The value.
- `required String label`: The label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeSelect<String>(
          label: 'Paper size',
          value: paper,
          items: const [
            PolariscopeSelectItem(value: 'A4', label: 'A4'),
            PolariscopeSelectItem(value: 'A5', label: 'A5'),
            PolariscopeSelectItem(value: 'Letter', label: 'Letter'),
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
