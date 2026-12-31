# Slider in Retro Desktop

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/retro_desktop.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/retro_desktop.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/retro_desktop.md) for a value people know from a knob, such as the temperature of a room.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Set the volume

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSlider(
            value: volume,
            max: 100,
            divisions: 20,
            label: Text('Volume'),
            onChanged: (next) => setState(() => volume = next),
          ),
          const SizedBox(height: 12),
          Text('Volume ${volume.round()}%'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: The number.
- `max`: The greatest number.
- `divisions`: Into how many steps it is divided; null for none.
- `label`: The label above it.
- `valueLabel`: Writes the number, for its label and for a screen reader; null writes how far it is between `min` and `max`, as a percentage.
- `onChanged`: Called with the new value; null disables it.

API: [RetroDesktopSlider](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** The arrow keys move it by a step. In most design systems it is one Tab stop, Page Up and Page Down move it by a larger step, and Home and End to the ends.
- **Screen readers.** It is read with its label and its value. Give the value words where a percentage says too little, such as "12 books".
- **Direction and type.** The low end is at the reading start, so in right-to-left text Left raises the value.
