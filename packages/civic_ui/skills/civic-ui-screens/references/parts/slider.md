# Slider: `CivicSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`CivicNumberField`](number-field.md) for an exact number.
- [`CivicRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`CivicDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`CivicSlider(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps there are; null for none.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `bool isQuestion = false`: Whether the label is larger, for a question that isn't one of several fields in a form.
- `String Function(double)? valueLabel`: Writes a value, such as "40 minutes", also for a screen reader; a number when null.
- `bool showLimits = true`: Whether `min` and `max` are shown below it.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse cursor over it, which can be a `WidgetStateMouseCursor`; the usual ones when null.

Has to be true: `min < max`; `divisions == null || divisions > 0`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 50;

  @override
  Widget build(BuildContext context) => CivicSlider(
    labelText: 'Volume',
    value: volume,
    max: 100,
    divisions: 20,
    valueLabel: (v) => 'Volume ${v.round()}%',
    onChanged: (next) => setState(() => volume = next),
  );
}
```
