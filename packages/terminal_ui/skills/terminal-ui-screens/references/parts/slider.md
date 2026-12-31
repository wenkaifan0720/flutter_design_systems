# Slider: `TermSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`TermNumberField`](number-field.md) for an exact number.
- [`TermRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`TermDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`TermSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `required String semanticLabel`: The name for a screen reader.
- `double min = 0`: The least value.
- `double max = 1`: The greatest value.
- `double? step`: How far an arrow key moves it; null is a hundredth of the range.
- `int? divisions`: How many steps there are; null for any value.
- `String Function(double)? semanticFormatterCallback`: Writes the value for a screen reader; null writes a percentage.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermSlider(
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
