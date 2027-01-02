# Colour picker: `Fluent2ColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`Fluent2RadioGroup`](radio-group.md) for a few set colours.

## How it is made

`Fluent2ColorPicker(…)`

- `required RawColorController controller`: The selected colour.
- `bool showAlpha = false`: Whether the opacity can be chosen too.
- `bool showRgb = false`: Whether red, green and blue have fields too, from 0 to 255.

## Its pieces

`RawColorController(initial)`: Holds the colour of a picker, and keeps the hue when the colour is a grey.

- `Color initial = const Color(0xFF000000)`: A controller that starts with `initial`.

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  final color = RawColorController(const Color(0xff32628c));
  @override
  void dispose() {
    color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2ColorPicker(controller: color, showRgb: true),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: color,
            builder: (context, _) => Text(
              "Colour: #${(color.color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}",
            ),
          ),
        ],
      ),
    ),
  );
}
```
