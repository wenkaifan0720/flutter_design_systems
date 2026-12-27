# Number field

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for digits that are not an amount, such as a phone number.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/cupertino.md).

## Choose a quantity

```dart
import 'package:appliance_ui/appliance_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  int copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceStepper(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `semanticLabel`: Identifies the quantity being adjusted.
- `min`: Smallest quantity allowed.
- `max`: Largest quantity allowed.
- `value`: Current number of copies.
- `onChanged`: Keeps the field and the total in sync.

API: [ApplianceStepper](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceStepper-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the control. Depending on the look, use its increase and decrease actions or the Up and Down arrows on the value.
- **Screen readers.** Read the current quantity and the names of its adjustment controls. The total below the field also reports the number of copies.
- **Direction and type.** The adjustment controls follow the look’s reading order. Try a phone’s width with larger type to inspect the number and its neighbours.
