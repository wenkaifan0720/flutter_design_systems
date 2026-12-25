# Color picker: `FrostedColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`FrostedRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`FrostedColorPicker(…)`

- `required Color value`: The current colour.
- `required ValueChanged<Color> onChanged`: Receives the chosen colour.
- `bool showAlpha = false`: Includes a control for opacity.
- `bool showHex = true`: Whether it has the hex field.

## Choose a colour

Change the hue and then adjust the colour. The hexadecimal readout shows the red, green and blue channels of the new colour.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedColorPicker(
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
