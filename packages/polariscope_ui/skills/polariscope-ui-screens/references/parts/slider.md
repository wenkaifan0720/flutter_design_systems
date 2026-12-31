# Slider: `PolariscopeSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`PolariscopeNumberField`](number-field.md) for an exact number.
- [`PolariscopeRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`PolariscopeDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`PolariscopeSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps; when null, any value can be chosen.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: The value as a screen reader reads it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeSlider(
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
