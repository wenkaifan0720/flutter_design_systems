# Slider in Liquid Glass

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/liquid_glass.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/liquid_glass.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/liquid_glass.md) for a value people know from a knob, such as the temperature of a room.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Set the volume

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassSlider(
          value: volume,
          max: 100,
          step: 5,
          ticks: const [
            GlassSliderTick(0),
            GlassSliderTick(25),
            GlassSliderTick(50),
            GlassSliderTick(75),
            GlassSliderTick(100),
          ],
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
  const GlassApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Where the knob is, from `min` to `max`.
- `onChanged`: Called while the knob is pulled, and once more with where it will rest; also for keys and screen readers.
- `onChangeEnd`: Called with the value when the knob is touched, and when it is let go.
- `min`: The values at the two ends.
- `max`: The values at the two ends.
- `step`: How far the values the knob can rest on are apart; anywhere when null.
- `ticks`: Marks under the line. Without a `step`, marks without a name are the only values, and marks with one catch the knob close by.
- `neutralValue`: The value from which the line is coloured to the knob; from its start when null.
- `showThumb`: Whether it has a knob; without one the line is pulled from anywhere.
- `color`: The colour of the line up to the knob; a blue when null.
- `semanticLabel`: What a screen reader calls it.
- `semanticFormatterCallback`: How a screen reader says a value; as a share of the way in percent when null.

API: [GlassSlider](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
