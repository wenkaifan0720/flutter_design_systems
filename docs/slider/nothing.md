# Slider in Nothing OS

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/nothing.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/nothing.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/nothing.md) for a value people know from a knob, such as the temperature of a room.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Set the volume

Without `divisions` it is a thin line with a round knob, with them a thick track with a dot at each step. `NothingSlider.steps` is a row of short bars for a few values, and `NothingSlider.thick` a tall pill that fills up, with an icon in it.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingSlider(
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
  const NothingApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the new value while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: How many steps it has; null for none.
- `stepButtons`: Whether a slider with `divisions` has a button at each end.
- `decreaseLabel`: The name of the button for less, for a screen reader; null takes `semanticLabel` and "−".
- `increaseLabel`: The name of the button for more, for a screen reader; null takes `semanticLabel` and "+".
- `semanticLabel`: The name for a screen reader.
- `semanticFormatterCallback`: What a screen reader reads for a value; null reads it in percent.
- `label`: The text above the knob while it moves, such as the value.
- `icon`: The icon at the start of a high slider, such as a sun or a speaker.
- `onChangeStart`: Called with the value when a drag starts.
- `onChangeEnd`: Called with the value when a drag ends.

API: [NothingSlider](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** The arrow keys move it by a step. In most design systems it is one Tab stop, Page Up and Page Down move it by a larger step, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end is at the reading start, so in right-to-left text Left raises the value.
