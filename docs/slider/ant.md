# Slider in Ant Design

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/ant.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/ant.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/ant.md) for a value people know from a knob, such as the temperature of a room.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Set the volume

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          tooltip: (volume) => '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Where it stands.
- `onChanged`: Called while it is dragged; null turns it off.
- `min`: Its least value.
- `max`: Its largest value.
- `divisions`: How many steps it has; any value when null.
- `marks`: Words under some of its values, each with a dot on the line.
- `showTicks`: Whether each of the `divisions` has a dot on the line.
- `fillFrom`: Where the filled part starts; at `min` when null. For a value that goes both ways, such as an exposure, give it the middle.
- `tooltip`: What the bubble says for a value; the number when null.
- `semanticLabel`: What a screen reader calls it.
- `semanticFormatterCallback`: What a screen reader says for a value; the bubble's words when null.

API: [AntSlider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
