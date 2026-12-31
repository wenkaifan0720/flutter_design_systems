# Select: `HologramSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`HologramRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`HologramCombobox`](combobox.md) for a list long enough to search.
- [`HologramMultiSelect`](multi-select.md) for several answers.

## How it is made

`HologramSelect<T>(…)`

- `required List<HologramSelectItem<T>> items`: The options.
- `required T? value`: The chosen value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether it has to be filled in.
- `FocusNode? focusNode`: The focus node; null creates one.
- `RawStyle? menuStyle`: The style of the list, as `HologramMenu.style`.

## Its pieces

`HologramSelectItem<T>(…)`: An option of a `HologramSelect`.

- `required T value`: The value to choose.
- `required String label`: The text.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            HologramSelectItem(value: 'A4', label: 'A4'),
            HologramSelectItem(value: 'A5', label: 'A5'),
            HologramSelectItem(value: 'Letter', label: 'Letter'),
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
