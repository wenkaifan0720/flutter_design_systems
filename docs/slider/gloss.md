# Slider in Gloss

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/gloss.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/gloss.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/gloss.md) for a value people know from a knob, such as the temperature of a room.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Set the volume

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

void main() => runApp(
  const GlossApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Current volume on the track.
- `max`: Highest volume the thumb can reach.
- `divisions`: Number of equal intervals on the track.
- `semanticLabel`: Names the volume control.
- `semanticFormatterCallback`: How a screen reader says the value ((v) => '${v.round()} km'); null reads a percentage, as Flutter's Slider does.
- `onChanged`: Receives the new volume.

API: [GlossSlider](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
