# Slider in Civic

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/civic.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/civic.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/civic.md) for a value people know from a knob, such as the temperature of a room.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Set the volume

Tab reaches the thumb; the arrow keys move it a step, Home and End to its ends.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 50;

  @override
  Widget build(BuildContext context) => CivicSlider(
    labelText: 'Volume',
    value: volume,
    max: 100,
    divisions: 20,
    valueLabel: (v) => 'Volume ${v.round()}%',
    onChanged: (next) => setState(() => volume = next),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Receives the value as it moves.
- `min`: The track’s start.
- `max`: The track’s end.
- `divisions`: How many steps the track has.
- `labelText`: Asks for the value.
- `valueLabel`: Says the value as text, over the track and to a screen reader.

API: [CivicSlider](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
