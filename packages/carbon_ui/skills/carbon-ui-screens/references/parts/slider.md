# Slider: `CarbonSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`CarbonNumberField`](number-field.md) for an exact number.
- [`CarbonRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`CarbonDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`CarbonSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it moves; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps there are between `min` and `max`; null allows any value.
- `String? labelText`: The label above it.
- `bool showRange = true`: Whether `min` and `max` show at the ends.
- `bool showInput = true`: Whether there is a field to type the value.
- `String? semanticLabel`: The name for a screen reader; null uses `labelText`.
- `String Function(double)? valueText`: Writes a value with its unit, such as "20 minutes", for the ends and for a screen reader; null writes only the number.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag ends, such as to save it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `min < max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          valueText: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
