# Slider: `HologramSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`HologramNumberField`](number-field.md) for an exact number.
- [`HologramRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`HologramDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`HologramSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it moves; null disables it.
- `double min = 0`: The smallest value.
- `double max = 1`: The largest value.
- `int? divisions`: The number of steps; null allows any value.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a value; null uses the percentage.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `min < max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramSlider(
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
