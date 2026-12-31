# Slider in Frosted Glass

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/frosted.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/frosted.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/frosted.md) for a value people know from a knob, such as the temperature of a room.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Set the volume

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

void main() => runApp(
  const FrostedApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The value.
- `max`: The highest value.
- `divisions`: How many steps there are; null moves freely.
- `semanticLabel`: Its name for a screen reader.
- `semanticFormatterCallback`: Writes a value for a screen reader, as in Flutter's `Slider`; null reads the percentage.
- `onChanged`: Called with each new value; null disables it.

API: [FrostedSlider](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** The arrow keys move it by a step. In most design systems it is one Tab stop, Page Up and Page Down move it by a larger step, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end is at the reading start, so in right-to-left text Left raises the value.
