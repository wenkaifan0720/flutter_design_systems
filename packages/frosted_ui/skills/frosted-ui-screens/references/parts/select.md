# Select: `FrostedSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`FrostedRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`FrostedCombobox`](combobox.md) for a list long enough to search.
- [`FrostedMultiSelect`](multi-select.md) for several answers.

## How it is made

`FrostedSelect<T>(…)`

- `required List<FrostedSelectOption<T>> options`: Paper sizes in menu order.
- `T? value`: Currently committed paper size.
- `ValueChanged<T>? onChanged`: Runs when the reader chooses a paper size.
- `String? labelText`: Visible name of the selection field.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `String? hintText`: What the well says before anything is chosen (Select, by default).
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`: A help line under the well.
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`: What is wrong, under the well in place of the `helperText`.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`FrostedSelectOption<T>(value, label, …)`

- `T value`: What choosing it hands to `FrostedSelect.onChanged`.
- `Widget label`: Its text, in the well once chosen and in the menu.
- `Widget? note`: A quiet note at the end of its menu row.
- `bool enabled = true`: Whether it can be chosen; a disabled one stands faded in the menu.

## Choose a paper size

Open Paper size and choose A5 or Letter. The print summary reflects the committed choice.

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
