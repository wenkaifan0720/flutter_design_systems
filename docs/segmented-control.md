# Segmented control

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group.md) for options that can be on together.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/cupertino.md).

## Choose a reporting period

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceSegmentedButton<String>(
          segments: const [
            ApplianceSegment(value: 'Week', label: Text('Week')),
            ApplianceSegment(value: 'Month', label: Text('Month')),
          ],
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `segments`: Available reporting periods in reading order.
- `value`: Period currently selected.
- `onChanged`: Receives the chosen period.

API: [ApplianceSegmentedButton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSegmentedButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
