# Slider: `LedgerSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`LedgerStepper`](number-field.md) for an exact number.
- [`LedgerRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`LedgerDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`LedgerSlider(…)`

- `required Widget label`: Its label, and its name for a screen reader.
- `required double value`: The value.
- `ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag or a key press is over.
- `double min = 0`: The least value.
- `double max = 1`: The greatest value.
- `int? divisions`: How many steps there are; null for any value.
- `String Function(double)? format`: Writes the value.
- `String? unit`: The unit after the value, such as "pages".
- `bool showLabel = true`: Whether `label` is shown.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse cursor; null is a pointing hand on the line, and a grabbing one on the thumb.

Has to be true: `max > min`; `divisions == null || divisions > 0`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerSlider(
          value: volume,
          max: 100,
          divisions: 20,
          label: Text('Volume'),
          format: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
