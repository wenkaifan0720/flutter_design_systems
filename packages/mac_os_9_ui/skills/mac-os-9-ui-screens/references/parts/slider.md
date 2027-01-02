# Slider: `MacOs9Slider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`MacOs9NumberField`](number-field.md) for an exact number.
- [`MacOs9RangeSlider`](range-slider.md) for a lowest and a highest value.
- [`MacOs9DialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`MacOs9Slider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `double min = 0`: The smallest value.
- `double max = 1`: The largest value.
- `int? divisions`: The number of steps, of which up to 20 have a mark each; null allows every value and has no marks.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user begins to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user lets go.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value; null says the percentage.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Holds its states, for you to listen to; null creates one.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9Slider(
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
