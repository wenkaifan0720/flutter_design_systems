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

- `value`: The value, from `min` to `max`.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: The number of steps between `min` and `max`; null for any value.
- `format`: The text of a value, such as `20` or `70%`.
- `unit`: The unit after the value, such as `pages`.
- `label`: The label above it, also the name for a screen reader.
- `onChanged`: Called with the new value; null disables it.

API: [MinimalSlider](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** The arrow keys move it by a step. In most design systems it is one Tab stop, Page Up and Page Down move it by a larger step, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end is at the reading start, so in right-to-left text Left raises the value.
