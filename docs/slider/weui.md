# Slider in WeUI

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/weui.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/weui.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/weui.md) for a value people know from a knob, such as the temperature of a room.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Set the volume

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSlider(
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
  const WeApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the new value while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: The number of steps; null for none.
- `semanticLabel`: The name for a screen reader.
- `label`: The value as a text, after the slider.
- `onChangeStart`: Called with the value when a drag starts.
- `onChangeEnd`: Called with the value when a drag ends.
- `semanticFormatterCallback`: Returns what a screen reader says for a value; a percentage when null.

API: [WeSlider](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** The arrow keys move it by a step. In most design systems it is one Tab stop, Page Up and Page Down move it by a larger step, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end is at the reading start, so in right-to-left text Left raises the value.
