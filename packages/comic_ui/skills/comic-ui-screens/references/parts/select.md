# Select: `ComicSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ComicRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`ComicCombobox`](combobox.md) for a list long enough to search.
- [`ComicMultiSelect`](multi-select.md) for several answers.

## How it is made

`ComicSelect<T>(…)`

- `required List<ComicSelectOption<T>> options`: The options, in order.
- `T? value`: The selected value; null for none.
- `ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is selected; "Choose" in the app's language when null.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`ComicSelectOption<T>(value, label, …)`: An option of a `ComicSelect`.

- `T value`: Its value.
- `String label`: The label.
- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            ComicSelectOption('A4', 'A4'),
            ComicSelectOption('A5', 'A5'),
            ComicSelectOption('Letter', 'Letter'),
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
