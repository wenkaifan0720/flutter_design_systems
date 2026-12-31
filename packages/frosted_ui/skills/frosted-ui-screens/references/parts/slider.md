# Slider: `FrostedSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`FrostedNumberField`](number-field.md) for an exact number.
- [`FrostedRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`FrostedDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`FrostedSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `required String semanticLabel`: Its name for a screen reader.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps there are; null moves freely.
- `String Function(double)? semanticFormatterCallback`: Writes a value for a screen reader, as in Flutter's `Slider`; null reads the percentage.
- `ValueChanged<double>? onChangeStart`: Called when a drag, a press or a key begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called with the last value of a drag, a press or a key.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `MouseCursor? mouseCursor`: The mouse pointer; a `WidgetStateMouseCursor` can differ while it is dragged or disabled.

Has to be true: `max > min`; `divisions == null || divisions > 0`; `value >= min && value <= max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedSlider(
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
