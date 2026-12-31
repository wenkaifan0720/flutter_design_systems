# Slider: `SpectrumSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`SpectrumNumberField`](number-field.md) for an exact number.
- [`SpectrumRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`SpectrumDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`SpectrumSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps; when null, any value can be chosen.
- `double? fillFrom`: The value from which it is filled; `min` when null.
- `String? labelText`: The label.
- `String? valueText`: The value as text, shown beside the label; null for none.
- `SpectrumSize? size`: The size of the text and the handle; when null, that of its form, or medium without one.
- `bool? emphasized`: Whether the filled part has the accent colour instead of grey; when null, as in its form.
- `bool isThick = false`: Whether the line is thick.
- `bool isPrecise = false`: Whether the handle is narrow, which hides less of the line.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `String Function(double)? semanticFormatterCallback`: Writes the value for a screen reader, such as "20 degrees"; as a percentage when null.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `min < max`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 40;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SpectrumSlider(
          value: volume,
          max: 100,
          divisions: 20,
          labelText: 'Volume',
          valueText: '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
      ],
    ),
  );
}
```
