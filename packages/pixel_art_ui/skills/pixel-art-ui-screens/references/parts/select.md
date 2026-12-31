# Select: `PixelSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`PixelRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`PixelCombobox`](combobox.md) for a list long enough to search.
- [`PixelTagInput`](multi-select.md) for several answers.

## How it is made

`PixelSelect<T>(…)`

- `required List<PixelSelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is selected.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether it must be filled in.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `PixelStyle? menuStyle`: The style of its menu, over `PixelThemeData.menuStyle`.

## Its pieces

`PixelSelectItem<T>(…)`: An option of a `PixelSelect`.

- `required T value`: The value.
- `required String label`: The label.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            PixelSelectItem(value: 'A4', label: 'A4'),
            PixelSelectItem(value: 'A5', label: 'A5'),
            PixelSelectItem(value: 'Letter', label: 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const PixelGapY(6),
        PixelText('Print on $paper'),
      ],
    ),
  );
}
```
