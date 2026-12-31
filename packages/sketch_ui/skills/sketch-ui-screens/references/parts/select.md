# Select: `SketchSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`SketchRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`SketchCombobox`](combobox.md) for a list long enough to search.
- [`SketchTagInput`](multi-select.md) for several answers.

## How it is made

`SketchSelect<T>(…)`

- `required List<SketchSelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while nothing is chosen.
- `Widget? hint`: Shown while nothing is chosen, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `SketchStyle? menuStyle`: The style of the list; it overrides `SketchThemeData.menuStyle`.

## Its pieces

`SketchSelectItem<T>(…)`: An option of a `SketchSelect`.

- `required T value`: The value that choosing it gives.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.
- `Widget? child`: What the list shows for it, in place of `label`.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            SketchSelectItem(value: 'A4', label: 'A4'),
            SketchSelectItem(value: 'A5', label: 'A5'),
            SketchSelectItem(value: 'Letter', label: 'Letter'),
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
