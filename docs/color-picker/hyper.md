# Color picker in HyperOS

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hyper.md) for a few set colours.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Choose a colour

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      child: HyperColorPicker(
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The current colour.
- `onChanged`: Called with the new colour as it changes.
- `showAlpha`: Whether to show a strip for the opacity.
- `style`: The text style, and with `iconColor` the colour of the rings you drag.

API: [HyperColorPicker](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each control is a Tab stop. The arrow keys move it by a step, with Shift by ten.
- **Screen readers.** Each control is read with its name and its value.
- **Direction and type.** The hexadecimal code is written from left to right in every language.
