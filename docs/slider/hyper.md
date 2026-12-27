# Slider in HyperOS

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hyper.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/hyper.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/hyper.md) for a value people know from a knob, such as the temperature of a room.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Set the volume

The track is coloured up to the knob.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperSlider(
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
  const HyperApp(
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
- `label`: The value as text. It shows above the knob while you drag, and a screen reader reads it.
- `style`: The levers for this slider: `const HyperFeel(accent: Color(0xFFE8833A)).asStyle()` colours its track, and `corners: 0` makes track and knob square.

API: [HyperSlider](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
