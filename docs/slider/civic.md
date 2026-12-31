# Slider in Civic

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/civic.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/civic.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/civic.md) for a value people know from a knob, such as the temperature of a room.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Set the volume

Tab reaches the thumb; the arrow keys move it a step, Home and End to its ends.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 50;

  @override
  Widget build(BuildContext context) => CivicSlider(
    labelText: 'Volume',
    value: volume,
    max: 100,
    divisions: 20,
    valueLabel: (v) => 'Volume ${v.round()}%',
    onChanged: (next) => setState(() => volume = next),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The value, between `min` and `max`.
- `onChanged`: Called with the new value while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: How many steps there are; null for none.
- `labelText`: The label.
- `valueLabel`: Writes a value, such as "40 minutes", also for a screen reader; a number when null.

API: [CivicSlider](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop. The arrow keys move it by a step, Page Up and Page Down by a larger one, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end stands at the reading start, so in right-to-left text Left raises the value.
