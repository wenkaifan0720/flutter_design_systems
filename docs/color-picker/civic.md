# Color picker in Civic

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/civic.md) for a few set colours.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a colour

```dart
import 'package:civic_ui/civic_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  final color = RawColorController(const Color(0xFF1D70B8));
  @override
  void dispose() {
    color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CivicColorPicker(labelText: 'Colour', controller: color),
        ValueListenableBuilder(
          valueListenable: color,
          builder: (context, _, _) {
            final rgb = color.color.toARGB32() & 0xFFFFFF;
            return Text(
              'Colour: #${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}',
            );
          },
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `controller`: Holds the colour chosen.
- `swatches`: Named colours to choose from, each read by its name.
- `showCustom`: Shows the hue and shade controls and the hex code box.
- `showAlpha`: Shows a control for how see-through it is.
- `labelText`: Names the field.
- `hexLabel`: Names the hex code box.

API: [CivicColorPicker](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab between the picker’s adjustable controls. Use the arrows on the focused control and inspect the hexadecimal result.
- **Screen readers.** Read the names and values of the colour controls and the hex code beneath the picker.
- **Direction and type.** Try the picker in RTL and at 200% text. The hexadecimal value keeps its written order.
