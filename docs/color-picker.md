# Color picker

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) for a few set colours.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/cupertino.md).

## Choose a colour

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      child: AntColorPicker(
        semanticLabel: 'Ink',
        showText: true,
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The colour.
- `onChanged`: Called with the colour as it changes; null turns it off.
- `semanticLabel`: What a screen reader calls it.
- `showAlpha`: Whether it can be made clear.
- `showText`: Whether its number stands beside the square.
- `presets`: Colours to choose from, by their names, under the panel.
- `size`: How high it is.

API: [AntColorPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab between the picker’s adjustable controls. Use the arrows on the focused control and inspect the hexadecimal result.
- **Screen readers.** Read the names and values of the colour controls and the hex code beneath the picker.
- **Direction and type.** Try the picker in RTL and at 200% text. The hexadecimal value keeps its written order.
