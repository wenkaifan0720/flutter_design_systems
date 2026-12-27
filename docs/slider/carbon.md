# Slider in IBM Carbon

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/carbon.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/carbon.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/carbon.md) for a value people know from a knob, such as the temperature of a room.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Set the volume

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSlider(
          value: volume,
          max: 100,
          divisions: 20,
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
  const CarbonApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Where the thumb is.
- `onChanged`: Called as it moves; null turns the slider off.
- `min`: The least value.
- `max`: The most.
- `divisions`: How many steps the line has; smooth when null.
- `labelText`: What it sets, over it (Carbon's `labelText`).
- `showRange`: Whether the least and the most values show at the track's ends, in `valueText`'s text (Carbon's range labels).
- `showInput`: Whether a text input after the track shows the value and takes one typed (Carbon's, unless `hideTextInput`).
- `semanticLabel`: Its name, for a screen reader; null: `labelText`.
- `valueText`: The value as text ("20 minutes"), for a screen reader and the range labels.
- `onChangeStart`: Called as a drag starts.
- `onChangeEnd`: Called as it ends.
- `focusNode`: The thumb's focus node.
- `autofocus`: Whether it takes focus when it first appears.
- `style`: Overrides, over `CarbonThemeData.sliderStyle`: `RawStyle.backgroundColor` the colour of the stretch chosen and the thumb, `RawStyle.sideColor` the line; for each thumb's state, its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`; round of its own), `RawStyle.shadows`, its size (`RawStyle.fixedSize`, `RawStyle.minimumSize`, `RawStyle.maximumSize`) and the plate round it (`RawStyle.overlayColor`); the pointer over it (`RawStyle.mouseCursor`, resolved for the disabled and dragged states).

API: [CarbonSlider](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
