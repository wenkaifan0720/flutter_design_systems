# Slider

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field.md) for an exact number.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider.md) for a lowest and a highest value.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker.md) for a value people know from a knob, such as the temperature of a room.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/cupertino.md).

## Set the volume

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          semanticFormatterCallback: (v) => '${v.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SetVolume()),
  ),
);
```

## Parameters

- `value`: Current volume on the track.
- `max`: Highest volume the thumb can reach.
- `divisions`: Number of equal intervals on the track.
- `semanticLabel`: Names the volume control.
- `semanticFormatterCallback`: Announces the volume as a percentage.
- `onChanged`: Receives the new volume.

API: [ApplianceSlider](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the slider and use the arrows to adjust the volume. Try the same keys again in RTL.
- **Screen readers.** Read the control’s volume label and value, then the percentage printed beside the example.
- **Direction and type.** At 200% the number grows with the text. Switch direction to see where the low end of the track sits.
