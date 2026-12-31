# Slider: `MinimalSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`MinimalNumberField`](number-field.md) for an exact number.
- [`MinimalRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`MinimalDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`MinimalSlider(…)`

- `Widget? label`: The label above it, also the name for a screen reader.
- `required double value`: The value, from `min` to `max`.
- `ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a change is finished: after a drag, a press or a key.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps between `min` and `max`; null for any value.
- `String? valueLabel`: The text of the current value, ignored with a `format`.
- `String Function(double)? format`: The text of a value, such as `20` or `70%`.
- `String? unit`: The unit after the value, such as `pages`.
- `Widget? leadingIcon`: An icon before the track.
- `Widget? trailingIcon`: An icon after the track.
- `bool showLabel = true`: Whether the label and the value are shown above it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse cursor.

Has to be true: `min < max`; `divisions == null || divisions > 0`; `value >= min && value <= max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSlider(
          value: volume,
          max: 100,
          divisions: 20,
          label: Text('Volume'),
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
