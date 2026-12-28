# Color picker in Ant Design

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/ant.md) for a few set colours.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a colour

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      child: AntColorPicker(
        semanticLabel: 'Ink',
        showText: true,
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The colour.
- `onChanged`: Called with the colour as it changes; null turns it off.
- `semanticLabel`: What a screen reader calls it.
- `showAlpha`: Whether it can be made clear.
- `showText`: Whether its number stands beside the square.
- `presets`: Colours to choose from, by their names, under the panel.
- `size`: How high it is.

API: [AntColorPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab between the picker’s adjustable controls. Use the arrows on the focused control and inspect the hexadecimal result.
- **Screen readers.** Read the names and values of the colour controls and the hex code beneath the picker.
- **Direction and type.** Try the picker in RTL and at 200% text. The hexadecimal value keeps its written order.
