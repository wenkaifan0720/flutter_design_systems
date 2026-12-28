# Radio group

A radio group is one question with a few answers, one of which can be chosen.

**Use it** for two to five answers people compare before they choose.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for a longer list.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) when several answers can be chosen.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control.md) for a short choice that takes effect at once.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cupertino.md).

## Choose a delivery method

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntRadioGroup<String>(
          labelText: 'Delivery method',
          options: const ['Pickup', 'Courier'],
          groupValue: delivery,
          labelOf: (name) => name,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseDelivery()),
  ),
);
```

## Parameters

- `options`: The choices, in order.
- `labelOf`: Each choice's words.
- `groupValue`: The one chosen.
- `onChanged`: Called with the choice made; null turns the group off.
- `isEnabled`: Whether a choice can be made; all can when null.
- `direction`: Along the page, or down it.
- `labelText`: The group's name over it.
- `helperText`: A line under it.
- `errorText`: What is wrong, under it in place of `helperText`.
- `semanticLabel`: What a screen reader calls it; `labelText` when null.

API: [AntRadioGroup](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRadioGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Use Tab to enter the choices. Try the arrow keys in groups with roving focus, or Tab and Space on individually focusable radios.
- **Screen readers.** Each choice has a distinct name and a checked state. Read the confirmation after the group to hear the chosen delivery method.
- **Direction and type.** The options follow reading order. Try both directions and larger type on the phone to inspect the labels beside their controls.
