# Slider: `AntSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`AntInputNumber`](number-field.md) for an exact number.
- [`AntRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`AntDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`AntSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `int? divisions`: The number of steps; when null, any value can be chosen.
- `List<AntSliderMark> marks = const []`: Labels below some of the values, each with a dot on the line.
- `bool showTicks = false`: Whether there is a dot on the line for each of the `divisions`.
- `double? fillFrom`: The value from which it is filled; `min` when null.
- `String Function(double)? tooltip`: Returns the text above the handle for a value; the number when null.
- `bool showTooltip = true`: Whether the value is shown above a handle under the pointer or while it is dragged; never on a phone.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: Returns what a screen reader says for a value; when null, the text above the handle.
- `ValueChanged<double>? onChangeStart`: Called when a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `min < max`.

## Its pieces

`AntSliderMark(value, label)`: A label below a value of an `AntSlider`.

- `double value`: The value.
- `String label`: The label.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          tooltip: (volume) => '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
      ],
    ),
  );
}
```
