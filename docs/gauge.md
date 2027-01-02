# Gauge

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress.md) for a task that is running.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/cupertino.md).

## Check storage use

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});
  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100: fine below 60, a warning to 85, full past it.
  double used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      AntGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const AntChartValueFormat(suffix: ' GB'),
      ),
      AntButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value; outside `min` and `max` it is shown at the end.
- `min`: The lowest value.
- `max`: The highest value.
- `low`: Below this the value is low; null for no such limit.
- `high`: Above this the value is high; null for no such limit.
- `optimum`: The best value.
- `label`: The label under the value.
- `valueFormat`: How the value is written; as a percentage of the scale when null.
- `size`: The width.

API: [AntGauge](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It is read with its name and its value as your app writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. The value in the middle gets smaller where it doesn’t fit.
