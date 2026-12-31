# Slider: `GlossSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`GlossStepper`](number-field.md) for an exact number.
- [`GlossRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`GlossDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`GlossSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called while the value changes; null disables the slider.
- `double min = 0`: The least value.
- `double max = 1`: The most value.
- `int? divisions`: How many steps it has; null allows any value.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key starts to move it.
- `ValueChanged<double>? onChangeEnd`: Called when it stops.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(double)? semanticFormatterCallback`: The value as a screen reader reads it.
- `GlossStyle? thumbStyle`: The thumb's style, over `GlossThemeData.sliderThumbStyle`.
- `GlossStyle? trackStyle`: The track's style, over `GlossThemeData.sliderTrackStyle`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `min < max`; `value >= min && value <= max`.

## Set the volume

Move the handle, and the volume changes in steps of five.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSlider(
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
