# Colour picker: `AntColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`AntRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`AntColorPicker(…)`

- `required Color value`: The colour.
- `required ValueChanged<Color>? onChanged`: Called with the colour while it changes; null disables it.
- `bool showAlpha = true`: Whether the opacity can be chosen too.
- `bool showText = false`: Whether its number, such as #1677FF, is shown beside it.
- `Map<String, Color>? presets`: Colours to choose from, shown below the panel, with their names.
- `AntSize size = AntSize.middle`: The size.
- `required String semanticLabel`: The name for a screen reader.

## Its pieces

`AntSize`: `small`, `middle`, `large`

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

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
```
