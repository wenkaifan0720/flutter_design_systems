# Slider: `FrostedSlider`

A slider changes one value along a bounded track. Use it for adjustments people can judge as they move, such as sound level.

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
