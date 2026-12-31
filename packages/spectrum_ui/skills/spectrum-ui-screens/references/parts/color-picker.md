# Colour picker: `SpectrumColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`SpectrumRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`SpectrumColorPicker(…)`

- `required Color value`: The colour.
- `required ValueChanged<Color> onChanged`: Called with the new colour while it changes.
- `bool showAlpha = false`: Whether the opacity can be chosen too.
- `String? hueLabel`: The label of the slider for the hue; null for none.
- `String? alphaLabel`: The label of the slider for the opacity; null for none.
- `String? numberLabel`: The label of the field for the code; null for none.

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      // The picker writes the chosen colour's hex beside its swatch.
      child: SpectrumColorPicker(
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}
```
