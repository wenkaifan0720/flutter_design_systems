# Input group

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for an answer with nothing fixed beside it.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field.md) for an amount people step up and down.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/cupertino.md).

## Weigh a parcel

```dart
import 'package:appliance_ui/appliance_ui.dart';

class WeighParcel extends StatefulWidget {
  const WeighParcel({super.key});

  @override
  State<WeighParcel> createState() => _WeighParcelState();
}

class _WeighParcelState extends State<WeighParcel> {
  String weight = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffix: 'kg',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: WeighParcel()),
  ),
);
```

## Parameters

- `labelText`: Identifies the value and its unit.
- `suffix`: Fixed kilogram unit beside the editable value.
- `onChanged`: Receives only the editable portion.
- `keyboardType`: Requests a keyboard with decimal input.

API: [ApplianceInputGroup](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceInputGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the field and edit the number. The unit is fixed text and has no separate action.
- **Screen readers.** The field name includes “kilograms”. The summary below repeats the entered amount with its unit.
- **Direction and type.** Watch the unit beside the field in RTL. At large text sizes the field and the summary still share the width of a phone.
