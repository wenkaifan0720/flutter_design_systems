# Select: `BrutalSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`BrutalRadio`](radio-group.md) for a few answers that can all be in view.
- [`BrutalCombobox`](combobox.md) for a list long enough to search.
- [`BrutalTagInput`](multi-select.md) for several answers.

## How it is made

`BrutalSelect<T>(…)`

- `required List<BrutalSelectItem<T>> items`: The choices.
- `required T? value`: The selected value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with the chosen value; null disables the field.
- `String? labelText`: The label above the field.
- `String? hintText`: The text while nothing is selected.
- `String? helperText`: The help text below the field.
- `String? errorText`: The error text below the field.
- `Widget? label`: A label of your own, instead of `labelText`.
- `Widget? hint`: A widget while nothing is selected, instead of `hintText`.
- `Widget? helper`: A help text of your own, instead of `helperText`.
- `Widget? error`: An error of your own, instead of `errorText`.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`BrutalSelectItem<T>(…)`: A choice of a `BrutalSelect`.

- `required T value`: The value.
- `required Widget label`: The label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            BrutalSelectItem(value: 'A4', label: Text('A4')),
            BrutalSelectItem(value: 'A5', label: Text('A5')),
            BrutalSelectItem(value: 'Letter', label: Text('Letter')),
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
