# Select: `LedgerSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`LedgerRadio`](radio-group.md) for a few answers that can all be in view.
- [`LedgerCombobox`](combobox.md) for a list long enough to search.
- [`LedgerMultiSelect`](multi-select.md) for several answers.

## How it is made

`LedgerSelect<T>(…)`

- `required List<LedgerSelectItem<T>> items`: The options.
- `required T? value`: The chosen value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the value that is chosen; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen; null takes `LedgerLocalizations.chooseOne`.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool isRequired = false`: Whether something must be chosen.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`LedgerSelectItem<T>(…)`: An option of a `LedgerSelect`.

- `required T value`: The value it stands for.
- `required String label`: Its text, in the field and in the list.
- `Widget? icon`: The icon before its text in the list.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            LedgerSelectItem(value: 'A4', label: 'A4'),
            LedgerSelectItem(value: 'A5', label: 'A5'),
            LedgerSelectItem(value: 'Letter', label: 'Letter'),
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
