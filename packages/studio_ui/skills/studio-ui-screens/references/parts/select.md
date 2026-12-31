# Select: `StudioSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`StudioRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`StudioCombobox`](combobox.md) for a list long enough to search.
- [`StudioTagInput`](multi-select.md) for several answers.

## How it is made

`StudioSelect<T>(…)`

- `required List<StudioSelectItem<T>> items`: The options, in order.
- `required T? value`: The value of the chosen option; null when none is.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds an option in place of its label, in the list and in the field.

## Its pieces

`StudioSelectItem<T>(…)`: An option of a `StudioSelect`.

- `required T value`: The value that choosing it gives.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            StudioSelectItem(value: 'A4', label: 'A4'),
            StudioSelectItem(value: 'A5', label: 'A5'),
            StudioSelectItem(value: 'Letter', label: 'Letter'),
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
