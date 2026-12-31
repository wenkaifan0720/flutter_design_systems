# Select in Adobe Spectrum

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/spectrum.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/spectrum.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/spectrum.md) for several answers.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Choose a paper size

The list opens below the field, or above it when there is more room. The chosen item has a check.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumPicker<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            SpectrumPickerItem(value: 'A4', label: 'A4'),
            SpectrumPickerItem(value: 'A5', label: 'A5'),
            SpectrumPickerItem(value: 'Letter', label: 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The options, in order.
- `value`: The selected value; null for none.
- `onChanged`: Called with the new value; null disables it.
- `labelText`: The label.
- `hintText`: Shown while nothing is selected.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `quiet`: Whether it has no background and is only as wide as its text.
- `size`: The size; when null, that of its form, or medium without one.

API: [SpectrumPicker](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, a letter goes to the next answer that begins with it, Enter chooses, and Escape leaves the answer as it was.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
