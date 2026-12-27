# Combobox

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field.md) for narrowing a list on the page.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/cupertino.md).

## Find a city

```dart
import 'package:appliance_ui/appliance_ui.dart';

class FindCity extends StatefulWidget {
  const FindCity({super.key});

  @override
  State<FindCity> createState() => _FindCityState();
}

class _FindCityState extends State<FindCity> {
  String? city;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `labelText`: Names the field.
- `options`: The three city suggestions.
- `onSelected`: Commits the chosen city to the destination.

API: [ApplianceCombobox](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
