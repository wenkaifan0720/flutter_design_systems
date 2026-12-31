# Colour picker: `MinimalColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`MinimalRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`MinimalColorPicker(…)`

- `required Color value`: The colour.
- `ValueChanged<Color>? onChanged`: Called with the colour as it changes; null disables it.
- `bool showAlpha = false`: Whether it has a slider for the opacity.
- `List<Color> swatches = const []`: Colours to choose with one press, below the hex field.
- `double? areaHeight`: The height of the area; null uses the style's size, or 160.

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalColorPicker(
            value: color,
            onChanged: (next) => setState(() => color = next),
          ),
          const SizedBox(height: 12),
          Text(
            "Colour: #${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}",
          ),
        ],
      ),
    ),
  );
}
```
