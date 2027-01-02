# Checkbox group

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox.md) for a single yes or no.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cupertino.md).

## Choose alerts

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  static const options = ['Orders', 'Messages', 'Offers'];
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntCheckboxGroup<String>(
          labelText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: options,
          selectAllLabel: 'All alerts',
          labelOf: (option) => option,
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${options.where(alerts.contains).join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `labelOf`: The label of an option.
- `value`: The checked options.
- `onChanged`: Called with the checked options; null disables all of them.
- `isEnabled`: Whether an option can be selected; all can when null.
- `direction`: Whether the checkboxes are in a row or below each other.
- `labelText`: The label.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `required`: Whether at least one must be checked.
- `selectAllLabel`: The label of a checkbox above the others that checks or clears all of them; null for none.

API: [AntCheckboxGroup](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is a Tab stop, the one for all of them first. Space checks or clears it.
- **Screen readers.** The group is read with its question and its help or error. Each box is read with its label and whether it is checked, and the one for all as mixed while only some are.
- **Direction and type.** Each box is at the start of its label, on the right in right-to-left text. Long labels wrap beside it.
