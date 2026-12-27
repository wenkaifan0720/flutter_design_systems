# Slider in Art Deco

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/lacquer.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/lacquer.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/lacquer.md) for a value people know from a knob, such as the temperature of a room.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Set the volume

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSlider(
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

void main() => runApp(
  const LacquerApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Where the knob is.
- `onChanged`: Called as it moves; null turns it off.
- `min`: The least value.
- `max`: The most.
- `divisions`: How many steps; smooth when null.
- `semanticLabel`: Its name, for a screen reader.
- `valueText`: The value as text, for a screen reader.
- `onChangeStart`: Called as a drag starts.
- `onChangeEnd`: Called as it ends.
- `focusNode`: Supplies a focus node owned and disposed by the caller.

API: [LacquerSlider](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
