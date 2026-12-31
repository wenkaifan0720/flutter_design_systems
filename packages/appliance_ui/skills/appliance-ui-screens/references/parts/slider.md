# Slider: `ApplianceSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`ApplianceStepper`](number-field.md) for an exact number.
- [`ApplianceRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`ApplianceDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`ApplianceSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `double min = 0`: The least value.
- `double max = 1`: The largest value.
- `int? divisions`: The number of steps; null has none.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: Writes the value for a screen reader, as "40%"; null reads the number.
- `ValueChanged<double>? onChangeStart`: Called when the user begins to drag.
- `ValueChanged<double>? onChangeEnd`: Called when the user ends to drag.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse cursor, which can differ by state with a `WidgetStateMouseCursor`.

Has to be true: `min < max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          semanticFormatterCallback: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
