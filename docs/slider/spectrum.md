# Slider in Adobe Spectrum

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/spectrum.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/spectrum.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/spectrum.md) for a value people know from a knob, such as the temperature of a room.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Set the volume

The track is coloured up to the knob.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumSlider(
          value: volume,
          max: 100,
          divisions: 20,
          labelText: 'Volume',
          valueText: '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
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
- `valueText`: The value in words, at the end of that line.
- `labelText`: The name of the value, above the slider.
- `emphasized`: Whether the filled part is blue and not black.
- `isThick`: Whether the track is thick.

API: [SpectrumSlider](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
