# Slider in Minimal

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/minimal.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/minimal.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/minimal.md) for a value people know from a knob, such as the temperature of a room.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Set the volume

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSlider(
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
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Current volume on the track.
- `min`: The least value the thumb reaches (0 by default).
- `max`: Highest volume the thumb can reach.
- `divisions`: Number of equal intervals on the track.
- `format`: How each figure prints ((v) => '${(v * 100).round()}%'), on the line and to a screen reader. Figures and symbols only.
- `unit`: The word after the figure ("pages", "min"), announced with every value.
- `label`: Names the volume control.
- `onChanged`: Receives the new volume.

API: [MinimalSlider](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
