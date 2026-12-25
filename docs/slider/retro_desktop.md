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

- `value`: Current volume on the track.
- `max`: Highest volume the thumb can reach.
- `divisions`: Number of equal intervals on the track.
- `label`: Names the volume control.
- `valueLabel`: Formats the value as shown and as spoken.
- `onChanged`: Receives the new volume.

API: [RetroDesktopSlider](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
