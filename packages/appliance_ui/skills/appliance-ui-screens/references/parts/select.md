# Select: `ApplianceSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`ApplianceRadio`](radio-group.md) for a few answers that can all be in view.
- [`ApplianceCombobox`](combobox.md) for a list long enough to search.
- [`ApplianceTagInput`](multi-select.md) for several answers.

## How it is made

`ApplianceSelect<T>(…)`

- `required List<ApplianceSelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? labelText`: The label above it.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `String? hintText`: Shown when no option is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`; with one the select has an error.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`ApplianceSelectItem<T>(…)`: An option of an `ApplianceSelect`.

- `required T value`: The value it stands for.
- `required Widget label`: The label: a `Text` or any widget.
- `Widget? leading`: An icon before the label, in the list and on the button.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            ApplianceSelectItem(value: 'A4', label: Text('A4')),
            ApplianceSelectItem(value: 'A5', label: Text('A5')),
            ApplianceSelectItem(value: 'Letter', label: Text('Letter')),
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
