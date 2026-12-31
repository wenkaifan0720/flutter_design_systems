# Colour picker in IBM Carbon

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/carbon.md) for a few set colours.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a colour

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      // The picker prints the chosen colour's hex under its plane.
      child: CarbonColorPicker(
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The colour.
- `onChanged`: Called with the new colour, also while dragging.
- `showAlpha`: Whether the opacity can be chosen too.
- `style`: Its style, over `CarbonThemeData.colorPickerStyle`.

API: [CarbonColorPicker](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the area of shades is one Tab stop: Left and Right change the saturation, Up and Down the brightness, and with Shift they go ten steps at once. Each slider is another stop, and Page Up and Page Down move it by ten steps.
- **Screen readers.** Each control is read with its name and its value.
- **Direction and type.** The hexadecimal code is written from left to right in every language.
