# Slider: `CyberdeckSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`CyberdeckNumberField`](number-field.md) for an exact number.
- [`CyberdeckRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`CyberdeckDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`CyberdeckSlider(…)`

- `required double value`: The value, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps there are; null allows every value.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? valueText`: The value for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Widget? label`: What is shown above the handle while it is dragged, as Material's `Slider.label`; null for nothing.
- `MouseCursor? mouseCursor`: The mouse pointer; a `WidgetStateMouseCursor` can change with the states.

Has to be true: `min < max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSlider(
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
