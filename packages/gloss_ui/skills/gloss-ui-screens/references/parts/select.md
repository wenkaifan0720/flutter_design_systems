# Select: `GlossSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`GlossRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`GlossCombobox`](combobox.md) for a list long enough to search.
- [`GlossTagInput`](multi-select.md) for several answers.

## How it is made

`GlossSelect<T>(…)`

- `required List<GlossSelectItem<T>> items`: The choices.
- `required T? value`: The chosen value; null shows `hintText`.
- `required ValueChanged<T>? onChanged`: Called with the value chosen; null disables the select.
- `Widget? label`: Custom label content.
- `String? labelText`: The label above it.
- `Widget? hint`: Custom hint content.
- `String? hintText`: Shown while nothing is chosen.
- `Widget? helper`: Custom helper content.
- `String? helperText`: The help text under it.
- `Widget? error`: Custom error content.
- `String? errorText`: The error text under it.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`GlossSelectItem<T>(…)`: One choice of a `GlossSelect`.

- `required T value`: The value it stands for.
- `required Widget label`: Its text.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? leading`: An icon at the start.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            GlossSelectItem(value: 'A4', label: Text('A4')),
            GlossSelectItem(value: 'A5', label: Text('A5')),
            GlossSelectItem(value: 'Letter', label: Text('Letter')),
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
