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

- `value`: Where it stands.
- `onChanged`: Called with each value a drag or a key asks for; null turns it off.
- `min`: The least value.
- `max`: The most.
- `divisions`: How many steps it moves in; any value when null.
- `semanticLabel`: What a screen reader calls it.
- `label`: The value in words, after the line.
- `onChangeStart`: Called with the value as a drag begins.
- `onChangeEnd`: Called with the value as it ends.
- `semanticFormatterCallback`: What a screen reader says for a value; its share of the whole when null.

API: [WeSlider](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
