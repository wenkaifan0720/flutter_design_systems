# Select: `FrostedSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`FrostedRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`FrostedCombobox`](combobox.md) for a list long enough to search.
- [`FrostedMultiSelect`](multi-select.md) for several answers.

## How it is made

`FrostedSelect<T>(…)`

- `required List<FrostedSelectOption<T>> options`: The options.
- `T? value`: The selected value; null shows the hint.
- `ValueChanged<T>? onChanged`: Called with the selected value; null disables it.
- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? hintText`: The hint while nothing is selected; null uses "Select".
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below the field.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below the field, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Its pieces

`FrostedSelectOption<T>(value, label, …)`: An option of a `FrostedSelect`.

- `T value`: The value that it stands for.
- `Widget label`: Its label.
- `Widget? note`: The text at the end of its row.
- `bool enabled = true`: Whether it can be selected.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            FrostedSelectOption('A4', Text('A4')),
            FrostedSelectOption('A5', Text('A5')),
            FrostedSelectOption('Letter', Text('Letter')),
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
