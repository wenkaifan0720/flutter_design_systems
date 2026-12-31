# Colour picker: `StreamlineColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`StreamlineRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`StreamlineColorPicker(…)`

- `required Color value`: The colour.
- `required ValueChanged<Color> onChanged`: Called with each new colour.
- `bool showAlpha = false`: Whether the opacity can be changed.
- `List<StreamlineSwatch> swatches = const []`: Colours to choose from, below the sliders.

## Its pieces

`StreamlineSwatch(…)`: A colour that a `StreamlineColorPicker` offers.

- `required Color color`: The colour.
- `required String label`: The name, which a screen reader reads.

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      child: StreamlineColorPicker(
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}
```
