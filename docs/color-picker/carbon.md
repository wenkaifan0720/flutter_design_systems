# Color picker in IBM Carbon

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
- `onChanged`: Called with the new colour.
- `showAlpha`: Whether it offers the colour's alpha.
- `style`: Overrides, over `CarbonThemeData.colorPickerStyle`: the rule round the field, the strips and the swatch (`RawStyle.side`, else `RawStyle.sideColor`), the swatch's outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`) and `RawStyle.shadows`, the overlay on a thumb for its state (`RawStyle.overlayColor`), the hex code (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the padding round it all (`RawStyle.padding`) and its size (360 wide at most of its own).

API: [CarbonColorPicker](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab between the picker’s adjustable controls. Use the arrows on the focused control and inspect the hexadecimal result.
- **Screen readers.** Read the names and values of the colour controls and the hex code beneath the picker.
- **Direction and type.** Try the picker in RTL and at 200% text. The hexadecimal value keeps its written order.
