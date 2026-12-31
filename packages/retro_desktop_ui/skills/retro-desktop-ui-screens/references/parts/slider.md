# Slider: `RetroDesktopSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`RetroDesktopNumberField`](number-field.md) for an exact number.
- [`RetroDesktopRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`RetroDesktopDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`RetroDesktopSlider(…)`

- `required Widget label`: The label above it.
- `required double value`: The number.
- `double min = 0`: The least number.
- `double max = 1`: The greatest number.
- `int? divisions`: Into how many steps it is divided; null for none.
- `ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<double>? onChangeEnd`: Called with the number when the thumb is let go.
- `String Function(double)? valueLabel`: Writes the number, for its label and for a screen reader; null writes how far it is between `min` and `max`, as a percentage.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool showLabel = true`: Whether the label is shown; a screen reader reads it always.
- `double rowWidth = 240`: Its width in a row with other controls.
- `MouseCursor? mouseCursor`: The mouse pointer over it; null shows a hand.

Has to be true: `max > min`; `value >= min && value <= max`; `divisions == null || divisions > 0`.

Used with it: [`RetroDesktopSurface`](page.md).

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSlider(
            value: volume,
            max: 100,
            divisions: 20,
            label: Text('Volume'),
            onChanged: (next) => setState(() => volume = next),
          ),
          const SizedBox(height: 12),
          Text('Volume ${volume.round()}%'),
        ],
      ),
    ),
  );
}
```
