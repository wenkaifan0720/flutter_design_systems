# Slider: `NothingSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`NothingNumberField`](number-field.md) for an exact number.
- [`NothingRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`NothingDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`NothingSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps it has; null for none.
- `bool stepButtons = true`: Whether a slider with `divisions` has a button at each end.
- `String? decreaseLabel`: The name of the button for less, for a screen reader; null takes `semanticLabel` and "−".
- `String? increaseLabel`: The name of the button for more, for a screen reader; null takes `semanticLabel` and "+".
- `String? label`: The text above the knob while it moves, such as the value.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: What a screen reader reads for a value; null reads it in percent.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Has to be true: `min < max`.

`NothingSlider.steps(…)`: A row of `divisions` short bars, which are filled up to `value`. Needs `divisions`.

`NothingSlider.thick(…)`: A high bar that is filled up to `value`. Also takes `Widget? icon`. Without `stepButtons`, `decreaseLabel`, `increaseLabel`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingSlider(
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
