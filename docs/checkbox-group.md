# Checkbox group

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox.md) for a single yes or no.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cupertino.md).

## Choose alerts

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ApplianceCheckboxGroup<String>(
          labelText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: const ['Orders', 'Messages', 'Offers'],
          labelOf: (option) => option,
          selectAllLabel: 'All alerts',
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${[
                  for (final option in const ['Orders', 'Messages', 'Offers'])
                    if (alerts.contains(option)) option,
                ].join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `labelText`: The question, over the boxes.
- `helperText`: Says how to answer.
- `errorText`: Says what to fix, beside the fault lamp; each key's rim turns the danger red.
- `options`: Orders, Messages and Offers, in reading order.
- `labelOf`: Each option's words.
- `value`: The checked options.
- `onChanged`: Called with the checked options after a press.
- `selectAllLabel`: Adds a box over the options that checks or clears them all.

API: [ApplianceCheckboxGroup](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
