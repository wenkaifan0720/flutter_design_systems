# Slider: `LacquerSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`LacquerNumberField`](number-field.md) for an exact number.
- [`LacquerRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`LacquerDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`LacquerSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps; when null, any value can be chosen.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? valueText`: Writes the value for a screen reader; as a percentage when null.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag ends, such as to save it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `MouseCursor? mouseCursor`: The mouse cursor.

Has to be true: `min < max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
