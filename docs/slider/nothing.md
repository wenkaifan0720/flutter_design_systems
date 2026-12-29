# Slider in Nothing OS

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/nothing.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/nothing.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/nothing.md) for a value people know from a knob, such as the temperature of a room.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Set the volume

Without `divisions` it is a thin line with a round knob. With them it is a thick track with a dot at each step. `NothingSlider.steps` is a row of short bars for a few values. `NothingSlider.thick` is a tall pill that fills up, with an icon in it.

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

- `value`: The current value.
- `onChanged`: Called with the new value as the knob moves. Null disables the slider.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: The number of steps. Null allows any value.
- `stepButtons`: Whether minus and plus stand at the ends of a slider with `divisions`.
- `decreaseLabel`: The name of the minus button, for a screen reader.
- `increaseLabel`: The name of the plus button, for a screen reader.
- `semanticLabel`: The name of the slider, for a screen reader.
- `semanticFormatterCallback`: How a screen reader says a value. By default as a percentage.
- `label`: The value as text. It shows above the knob while you drag, and a screen reader reads it.
- `icon`: With `NothingSlider.thick`: an icon at its start, for example a sun or a speaker.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.

API: [NothingSlider](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
