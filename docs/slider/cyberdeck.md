# Slider in Cyberpunk

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cyberdeck.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/cyberdeck.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/cyberdeck.md) for a value people know from a knob, such as the temperature of a room.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Set the volume

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          valueText: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Where the thumb is.
- `onChanged`: Called as it moves; null turns the slider off.
- `min`: The least value.
- `max`: The most.
- `divisions`: How many steps it moves in; null for any value.
- `semanticLabel`: What a screen reader calls it.
- `valueText`: The value as a screen reader says it.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.
- `focusNode`: Its focus node.
- `autofocus`: Whether it takes focus when it first appears.
- `style`: Overrides, over `CyberdeckThemeData.sliderStyle`.

API: [CyberdeckSlider](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
