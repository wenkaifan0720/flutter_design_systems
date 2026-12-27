# Slider in Backlit

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/backlit.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/backlit.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/backlit.md) for a value people know from a knob, such as the temperature of a room.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Set the volume

The track is filled with light up to the knob.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitSlider(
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
  const BacklitApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The current value.
- `onChanged`: Receives the value as the knob moves; null turns it off.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: How many steps; null: any value.
- `semanticLabel`: Names the slider for a screen reader.
- `label`: The value in words, shown over the knob while it moves and read by a screen reader.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.

API: [BacklitSlider](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
