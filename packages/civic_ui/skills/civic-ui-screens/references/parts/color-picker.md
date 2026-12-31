# Colour picker: `CivicColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`CivicRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`CivicColorPicker(…)`

- `Color? value`: The selected colour, when there is no `controller`; black at first when null.
- `ValueChanged<Color>? onChanged`: Called with the new colour.
- `RawColorController? controller`: The controller of the colour; use it instead of `value`.
- `List<CivicColorSwatch> swatches = const []`: The named colours, in order.
- `bool showCustom = true`: Whether any colour can be chosen, also by its code.
- `bool showAlpha = false`: Whether the opacity can be chosen, with `showCustom`.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `String? hexLabel`: The label of the field for the code; `CivicLocalizations.hexCodeLabel` when null.

Has to be true: `swatches.length > 0 || showCustom`; `controller == null || value == null`.

## Its pieces

`CivicColorSwatch(color, name)`: A colour with a name for a `CivicColorPicker`.

- `Color color`: The colour.
- `String name`: The name, shown beside it.

`RawColorController(initial)`: Holds the colour of a picker, and keeps the hue when the colour is a grey.

- `Color initial = const Color(0xFF000000)`: A controller that starts with `initial`.

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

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
```
