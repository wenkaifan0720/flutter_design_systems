# Sparkline

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for the figure itself.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/cupertino.md).

## Read a five-day trend

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;
  String get period => alternate ? 'Week 2' : 'Week 1';
  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$period · ${requests.first.toInt()} requests on Monday, '
            '${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 8),
          AntSparkline(
            width: 120,
            height: 32,
            values: requests,
            semanticLabel:
                '$period daily requests: '
                '${requests.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `values`: The values, with the oldest first.
- `semanticLabel`: The name for a screen reader; null when a text beside it says the same.
- `width`: The width; all the available space when null.
- `height`: The height.
- `filled`: Whether the area below the line is filled.

API: [AntSparkline](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it takes no focus.
- **Screen readers.** Give it a description that says what the line shows, and put the figures that matter in words beside it.
- **Direction and type.** The words beside it follow the reading direction and the text size.
