# Colour picker in Streamline

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/streamline.md) for a few set colours.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose a colour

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

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The colour.
- `onChanged`: Called with each new colour.
- `showAlpha`: Whether the opacity can be changed.
- `swatches`: Colours to choose from, below the sliders.

API: [StreamlineColorPicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the area of shades is one Tab stop: Left and Right change the saturation, Up and Down the brightness, and with Shift they go ten steps at once. Each slider is another stop, and Page Up and Page Down move it by ten steps.
- **Screen readers.** Each control is read with its name and its value.
- **Direction and type.** The hexadecimal code is written from left to right in every language.
