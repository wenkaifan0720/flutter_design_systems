# Select: `TermSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`TermRadio`](radio-group.md) for a few answers that can all be in view.
- [`TermCombobox`](combobox.md) for a list long enough to search.
- [`TermTagInput`](multi-select.md) for several answers.

## How it is made

`TermSelect<T>(…)`

- `required List<TermSelectItem<T>> items`: The options.
- `required T? value`: The chosen value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the value that is chosen; null disables it.
- `String? labelText`: The label, in the top of the frame.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`TermSelect<T>.inline(…)`: A choice on one line, with the label before it. Also takes `int? labelCols`.

## Its pieces

`TermSelectItem<T>(…)`: An option of a `TermSelect`.

- `required T value`: The value it stands for.
- `required String label`: Its text; a screen reader reads it.
- `Widget? child`: What is shown in place of `label`, such as an icon with a text.
- `String? detail`: A second text beside it in the list.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            TermSelectItem(value: 'A4', label: 'A4'),
            TermSelectItem(value: 'A5', label: 'A5'),
            TermSelectItem(value: 'Letter', label: 'Letter'),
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
