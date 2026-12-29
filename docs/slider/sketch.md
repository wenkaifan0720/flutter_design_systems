# Slider in Sketch

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/sketch.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/sketch.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/sketch.md) for a value people know from a knob, such as the temperature of a room.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Set the volume

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchSlider(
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
  const SketchApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Where the thumb is.
- `onChanged`: Called as it moves; null turns the slider off.
- `min`: The least value.
- `max`: The most.
- `divisions`: How many steps the line has; smooth when null.
- `semanticLabel`: Its name, for a screen reader.
- `valueText`: The value as text, for a screen reader ("20 minutes").
- `onChangeStart`: Called as a drag starts.
- `onChangeEnd`: Called as it ends.
- `focusNode`: The thumb's focus node.
- `autofocus`: Whether it takes focus when it first appears.
- `style`: Overrides, over `SketchThemeData.sliderStyle`: `RawStyle.backgroundColor` the colour of the stretch chosen and the thumb, `RawStyle.sideColor` the line.

API: [SketchSlider](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
