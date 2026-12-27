# Slider in Northern Lights

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/northern_lights.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/northern_lights.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/northern_lights.md) for a value people know from a knob, such as the temperature of a room.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Set the volume

The track is coloured up to the knob.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraSlider(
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

void main() => runApp(
  const AuroraApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The current value.
- `onChanged`: Called with the new value as the knob moves. Null disables the slider.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: The number of steps. Null allows any value.
- `semanticLabel`: The name of the slider, for a screen reader.
- `semanticFormatterCallback`: How a screen reader says a value. By default as a percentage.
- `label`: The value as text. It shows above the knob while you drag, and a screen reader reads it.

API: [AuroraSlider](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
