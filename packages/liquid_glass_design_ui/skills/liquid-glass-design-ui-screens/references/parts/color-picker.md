# Colour picker: `GlassColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`GlassRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`GlassColorPicker(…)`

- `required Color value`: The colour chosen.
- `required ValueChanged<Color>? onChanged`: Called with the colour a tap, a drag or a key chooses; null: it can't be used.
- `String? title`: The title over it.
- `VoidCallback? onClose`: Called by its close button; null: it has none.
- `VoidCallback? onEyedropper`: Called by its eyedropper button, at the end of its head; null: it has none.
- `bool supportsOpacity = true`: Whether the colour's opacity can be chosen too.
- `GlassColorPickerMode mode = GlassColorPickerMode.grid`: What it shows first to choose from.
- `ValueChanged<GlassColorPickerMode>? onModeChanged`: Called when another way to choose is shown, so that it can be shown again next time, as Apple's picker remembers it.
- `List<Color> saved`: The saved colours, at the bottom.
- `ValueChanged<List<Color>>? onSavedChanged`: Called with the colours saved when the plus adds one; null: the plus keeps them only while it is there.
- `GlassColorPickerWords words = const GlassColorPickerWords()`: Its words.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassColorPickerMode`: `grid`, `spectrum`, `sliders`

`GlassColorPickerWords(…)`: The words on a `GlassColorPicker`, where they aren't the ones it has in the app's language.

- `String? grid`: The names of the three ways to choose.
- `String? spectrum`: The names of the three ways to choose.
- `String? sliders`: The names of the three ways to choose.
- `String? opacity`: The opacity's name, over its slider.
- `String? red`: The channels' names, over their sliders.
- `String? green`: The channels' names, over their sliders.
- `String? blue`: The channels' names, over their sliders.
- `String? hex`: What stands before the hex code's field.
- `String? save`: What a screen reader calls the button that saves the colour.
- `String? eyedropper`: What a screen reader calls the eyedropper button and the loupe it opens.

`GlassColorWell(…)`: A colour well, as iOS draws SwiftUI's ColorPicker: the colour in a disc inside a ring of every hue, 28 points across (35.5 on a wider screen).

- `required Color value`: The colour chosen.
- `required ValueChanged<Color>? onChanged`: Called with the colour chosen in the picker; null: it can't be used.
- `String? title`: The words over the picker, as the label beside the well reads.
- `bool supportsOpacity = true`: Whether the colour's opacity can be chosen too.
- `GlassColorPickerWords words = const GlassColorPickerWords()`: The picker's words.
- `String? semanticLabel`: The name for a screen reader.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});

  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Text('Ink'),
              GlassColorWell(
                value: color,
                title: 'Ink',
                onChanged: (next) => setState(() => color = next),
              ),
            ],
          ),
          GlassColorPicker(
            value: color,
            onChanged: (next) => setState(() => color = next),
          ),
        ],
      ),
    ),
  );
}
```
