# Slider: `WeSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`WeNumberField`](number-field.md) for an exact number.
- [`WeRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`WeDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`WeSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps; null for none.
- `String? label`: The value as a text, after the slider.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: Returns what a screen reader says for a value; a percentage when null.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `min < max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          label: '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
