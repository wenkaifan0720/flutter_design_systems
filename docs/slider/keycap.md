# Slider in Keycap

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/keycap.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/keycap.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/keycap.md) for a value people know from a knob, such as the temperature of a room.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Set the volume

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapSlider(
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
  const KeycapApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Where the key is.
- `max`: The most.
- `divisions`: How many steps the track has; smooth when null.
- `semanticLabel`: Its name, for a screen reader.
- `onChanged`: Called as it moves; null turns the slider off.
- `valueText`: The value as text, for a screen reader ("16 pt").

API: [KeycapSlider](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
