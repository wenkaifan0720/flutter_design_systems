# Slider: `BrutalSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`BrutalStepper`](number-field.md) for an exact number.
- [`BrutalRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`BrutalDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`BrutalSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables the slider.
- `double min = 0`: The least value.
- `double max = 1`: The greatest value.
- `int? divisions`: The number of steps; null for any value.
- `ValueChanged<double>? onChangeEnd`: Called when the user lets go.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: Writes a value for a screen reader.
- `MouseCursor? mouseCursor`: The mouse cursor, which can depend on the state as a `WidgetStateMouseCursor`; null uses a pointing hand on the track, an open hand on the knob and a closed one while it is dragged.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSlider(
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
