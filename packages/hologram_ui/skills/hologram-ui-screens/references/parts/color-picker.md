# Colour picker: `HologramColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`HologramRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`HologramColorPicker(…)`

- `required Color value`: The colour.
- `required ValueChanged<Color> onChanged`: Called with the new colour.
- `bool showAlpha = false`: Whether the opacity can be changed too.

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});

  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color ink = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      // The picker writes the ink's hex code under it.
      child: HologramColorPicker(
        value: ink,
        onChanged: (next) => setState(() => ink = next),
      ),
    ),
  );
}
```
