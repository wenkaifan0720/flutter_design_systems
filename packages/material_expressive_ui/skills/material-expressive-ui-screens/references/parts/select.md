# Select: `ExpressiveSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ExpressiveRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`ExpressiveCombobox`](combobox.md) for a list long enough to search.
- [`ExpressiveMultiSelect`](multi-select.md) for several answers.

## How it is made

`ExpressiveSelect<T>(…)`

- `required List<ExpressiveSelectOption<T>> options`: The options, in order.
- `required T? value`: The value of the chosen option; null for none.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Whether it is filled or has a border.
- `bool rounded = false`: Whether it has round ends.
- `bool tonal = false`: Whether it has the tonal colours.
- `String? labelText`: The label.
- `String? hintText`: Shown while nothing is selected.
- `Widget? leading`: An icon at the start.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ExpressiveMenuController? controller`: Opens and closes the menu.
- `double? menuMaxHeight`: The largest height of the menu; null for the height of the window.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `FormFieldValidator<T>? validator`: Checks the chosen value in a `Form`, and returns the error text, or null when the value is right.
- `FormFieldSetter<T>? onSaved`: Called with the chosen value when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself; when null, only with the `Form`.

## Its pieces

`ExpressiveMenuController()`: Opens and closes an `ExpressiveMenu` or an `ExpressivePopover`.

`ExpressiveSelectOption<T>(value, label, …)`: One option of an `ExpressiveSelect` or an `ExpressiveCombobox`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: What the menu shows in place of `label`.
- `Widget? icon`: An icon before the label.
- `Widget? supportingText`: A second line under the label in the menu.
- `bool enabled = true`: Whether it can be selected.

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            ExpressiveSelectOption('A4', 'A4'),
            ExpressiveSelectOption('A5', 'A5'),
            ExpressiveSelectOption('Letter', 'Letter'),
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
