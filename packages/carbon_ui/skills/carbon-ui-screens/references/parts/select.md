# Select: `CarbonSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`CarbonRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`CarbonCombobox`](combobox.md) for a list long enough to search.
- [`CarbonTagInput`](multi-select.md) for several answers.

## How it is made

`CarbonSelect<T>(…)`

- `required List<CarbonSelectItem<T>> items`: The options.
- `required T? value`: The value of the chosen option; null when there is none.
- `required ValueChanged<T>? onChanged`: Called with the value that is chosen; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? hintText`: Shown while nothing is chosen.
- `Widget? hint`: Shown while nothing is chosen, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `CarbonStyle? menuStyle`: The style of the list, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style`.

## Its pieces

`CarbonSelectItem<T>(…)`: An option of a `CarbonSelect`.

- `required T value`: What it stands for.
- `required String label`: Its label, also shown in the closed field when it is chosen.
- `bool enabled = true`: Whether it can be chosen.
- `Widget? child`: What the list shows for it, in place of `label`.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            CarbonSelectItem(value: 'A4', label: 'A4'),
            CarbonSelectItem(value: 'A5', label: 'A5'),
            CarbonSelectItem(value: 'Letter', label: 'Letter'),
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
