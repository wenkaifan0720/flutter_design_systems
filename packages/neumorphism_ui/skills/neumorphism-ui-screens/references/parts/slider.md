# Slider: `NeumorphicSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`NeumorphicNumberField`](number-field.md) for an exact number.
- [`NeumorphicRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`NeumorphicKnob`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`NeumorphicSlider(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required double value`: The value.
- `String semanticLabel = ''`: The name for a screen reader.
- `double min = 0`: The smallest value.
- `double max = 1`: The largest value.
- `int? divisions`: The number of steps; null moves freely.
- `ValueChanged<double>? onChanged`: Called as the value changes; null disables the slider.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag or a key has changed it.
- `String Function(double)? valueLabel`: Writes the value for a screen reader, such as "20 minutes"; null reads the number.
- `MouseCursor? mouseCursor`: The mouse cursor over it; a `WidgetStateMouseCursor` can differ by state.

Has to be true: `max >= min`; `divisions == null || divisions > 0`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          valueLabel: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
