# Slider: `ExpressiveSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`ExpressiveNumberField`](number-field.md) for an exact number.
- [`ExpressiveRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`ExpressiveDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`ExpressiveSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.
- `double min = 0`: The value at the start.
- `double max = 1`: The value at the end.
- `int steps = 0`: How many fixed values there are between `min` and `max`, without these two; 0 allows every value.
- `ExpressiveSliderSize size = ExpressiveSliderSize.extraSmall`: How thick it is.
- `bool centered = false`: Whether the track is filled from the middle.
- `Widget? icon`: An icon in the track, from `ExpressiveSliderSize.medium` on.
- `String Function(double)? valueLabel`: Writes the value, for a screen reader and above the handle while it moves.
- `String? semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse cursor.

Has to be true: `steps >= 0`; `min <= max`; `value >= min && value <= max`.

## Its pieces

`ExpressiveSliderSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveSlider(
          value: volume,
          max: 100,
          steps: 19,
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
