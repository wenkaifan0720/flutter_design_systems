# Select: `MinimalSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`MinimalRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`MinimalCombobox`](combobox.md) for a list long enough to search.
- [`MinimalMultiSelect`](multi-select.md) for several answers.

## How it is made

`MinimalSelect<T>(…)`

- `required String labelText`: The label, also the title of the sheet.
- `Widget? label`: Custom label content; a screen reader still reads `labelText`.
- `required T? value`: The selected value; null shows `hintText`.
- `required List<MinimalSelectOption<T>> options`: The options.
- `ValueChanged<T>? onChanged`: Called with the value that is selected; null disables it, and so does an empty `options`.
- `MinimalSelectPresentation presentation = MinimalSelectPresentation.menu`: Whether the options open in a menu or in a sheet.
- `String? hintText`: Shown while nothing is selected; `MinimalLocalizations.choose` when null.
- `Widget? hint`: Custom hint content; a screen reader still reads `hintText`.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? errorText`: The error text under it.
- `bool invalid = false`: Whether the row is red without an error text, for an app that shows the error elsewhere.

## Its pieces

`MinimalSelectOption<T>(value, label, …)`: An option of a `MinimalSelect`.

- `T value`: Its value.
- `String label`: Its label, also read by a screen reader and found by typing.
- `Widget? labelWidget`: Custom content in place of `label`, as `DropdownMenuEntry.labelWidget`.
- `Widget? subtitle`: A second line.
- `bool enabled = true`: Whether it can be chosen.
- `Widget? icon`: An icon before the label.

`MinimalSelectPresentation`: `menu`, `sheet`

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            MinimalSelectOption('A4', 'A4'),
            MinimalSelectOption('A5', 'A5'),
            MinimalSelectOption('Letter', 'Letter'),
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
