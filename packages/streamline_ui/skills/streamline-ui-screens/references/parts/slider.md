# Slider: `StreamlineSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`StreamlineNumberField`](number-field.md) for an exact number.
- [`StreamlineRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`StreamlineDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`StreamlineSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called as the value changes; null disables the slider.
- `double min = 0`: The least value.
- `double max = 1`: The largest value.
- `int? divisions`: How many steps it has; null moves freely.
- `ValueChanged<double>? onChangeStart`: Called when a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: The value as a screen reader says it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          semanticFormatterCallback: (value) => '${value.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
