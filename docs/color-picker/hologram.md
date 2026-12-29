# Color picker in Hologram

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hologram.md) for a few set colours.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a colour

In the field of shades, Left and Right change the saturation and Up and Down the brightness, ten steps with Shift; on the hue strip the arrow keys step the hue.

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

void main() => runApp(
  const HologramApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The colour.
- `onChanged`: Called with the new colour.
- `showAlpha`: Whether it offers the colour's alpha.
- `style`: Overrides, over `HologramThemeData.colorPickerStyle`: the rings' light (`sideColor`), the hex code (`foregroundColor`, `textStyle`) and the corners (`borderRadius`).

API: [HologramColorPicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each control is a Tab stop. The arrow keys move it by a step, with Shift by ten.
- **Screen readers.** Each control is read with its name and its value.
- **Direction and type.** The hexadecimal code is written from left to right in every language.
