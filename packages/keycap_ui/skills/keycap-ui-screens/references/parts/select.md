# Select: `KeycapSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`KeycapRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`KeycapCombobox`](combobox.md) for a list long enough to search.
- [`KeycapTagInput`](multi-select.md) for several answers.

## How it is made

`KeycapSelect<T>(…)`

- `required List<KeycapSelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `String? hintText`: Shown while nothing is chosen.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool well = false`: Whether it looks like a text field and not like a button, for a form with text fields.

## Its pieces

`KeycapSelectItem<T>(…)`: An option of a `KeycapSelect`.

- `required T value`: The value that choosing it gives.
- `required Widget label`: The label.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: The name for a screen reader, which is also what typing in the open list looks for; null uses the text of `label`.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            KeycapSelectItem(value: 'A4', label: Text('A4')),
            KeycapSelectItem(value: 'A5', label: Text('A5')),
            KeycapSelectItem(value: 'Letter', label: Text('Letter')),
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
