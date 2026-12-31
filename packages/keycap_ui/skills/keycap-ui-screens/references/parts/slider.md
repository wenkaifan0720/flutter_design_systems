# Slider: `KeycapSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`KeycapStepper`](number-field.md) for an exact number.
- [`KeycapRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`KeycapDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`KeycapSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called as the value changes; null disables the slider.
- `double min = 0`: The smallest value.
- `double max = 1`: The largest value.
- `int? divisions`: The number of steps; null moves freely.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? valueText`: Writes the value for a screen reader, such as "20 minutes"; null reads the number.
- `ValueChanged<double>? onChangeStart`: Called when a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag or a key has changed it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse cursor over it; a `WidgetStateMouseCursor` can differ by state.

Has to be true: `min < max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSlider(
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
