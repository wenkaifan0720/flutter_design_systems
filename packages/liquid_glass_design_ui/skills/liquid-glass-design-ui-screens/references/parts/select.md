# Select: `GlassMenuPicker`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`GlassRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`GlassComboBox`](combobox.md) for a list long enough to search.
- [`GlassTagInput`](multi-select.md) for several answers.

## How it is made

`GlassMenuPicker<T>(…)`

- `required T value`: The option chosen.
- `required List<T> options`: What can be chosen, in the menu's order.
- `required ValueChanged<T>? onChanged`: Called with the option chosen.
- `String Function(T)? labelOf`: An option's words, on the button and in the menu; its `toString` when null.
- `String? semanticLabel`: What a screen reader calls it, before the value.
- `bool glass = false`: Whether the button is made of glass, as in a toolbar or over a photo.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass for the button, with `glass`.
- `String? errorText`: What is wrong with the choice, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassKind`: `regular`, `clear`, `sheet`

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        Row(
          mainAxisSize: MainAxisSize.min,
          // Room for the keyboard's ring round the picker.
          spacing: 16,
          children: [
            const Text('Paper size'),
            GlassMenuPicker<String>(
              semanticLabel: 'Paper size',
              value: paper,
              options: const ['A4', 'A5', 'Letter'],
              onChanged: (value) => setState(() => paper = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}
```
