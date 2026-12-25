# Color picker in Polariscope

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/polariscope.md) for a few set colours.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a colour

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      child: PolariscopeColorPicker(
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The colour.
- `onChanged`: Called with each new colour.
- `showAlpha`: Whether it offers an opacity strip.

API: [PolariscopeColorPicker](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab between the picker’s adjustable controls. Use the arrows on the focused control and inspect the hexadecimal result.
- **Screen readers.** Read the names and values of the colour controls and the hex code beneath the picker.
- **Direction and type.** Try the picker in RTL and at 200% text. The hexadecimal value keeps its written order.
