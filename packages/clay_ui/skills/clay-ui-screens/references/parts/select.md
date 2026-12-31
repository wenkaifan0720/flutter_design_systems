# Select: `ClaySelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ClayRadio`](radio-group.md) for a few answers that can all be in view.
- [`ClayCombobox`](combobox.md) for a list long enough to search.
- [`ClayTagInput`](multi-select.md) for several answers.

## How it is made

`ClaySelect<T>(…)`

- `required List<ClaySelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while nothing is chosen.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`ClaySelectItem<T>(…)`: An option of a `ClaySelect`.

- `required T value`: The value that choosing it gives.
- `required Widget label`: The label.
- `Widget? leading`: An icon before the label in the list.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClaySelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            ClaySelectItem(value: 'A4', label: Text('A4')),
            ClaySelectItem(value: 'A5', label: Text('A5')),
            ClaySelectItem(value: 'Letter', label: Text('Letter')),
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
