# Slider: `FrostedSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`FrostedNumberField`](number-field.md) for an exact number.
- [`FrostedRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`FrostedDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`FrostedSlider(…)`

- `required double value`: Current volume on the track.
- `required ValueChanged<double>? onChanged`: Receives the new volume.
- `required String semanticLabel`: Names the volume control.
- `double min = 0`: The least value.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `String Function(double)? semanticFormatterCallback`: The text for a value as a screen reader reads it; null says the share of the way, as Flutter's Slider does.
- `ValueChanged<double>? onChangeStart`: The value as a drag, press or key step begins.
- `ValueChanged<double>? onChangeEnd`: The value the drag, press or key step ended on: the one to keep.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The cursor over the track and the knob; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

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
