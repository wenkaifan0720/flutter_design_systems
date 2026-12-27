# Sparkline

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) when people need to read the values.
- [Stat tile](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile.md) for the figure itself.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/sparkline/cupertino.md).

## Read a five-day trend

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
            '$period · ${requests.first.toInt()} requests on Monday, ${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 106,
            child: ApplianceSparkline(
              values: requests,
              semanticLabel:
                  '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
            ),
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadDailyTrend()),
  ),
);
```

## Parameters

- `values`: Daily counts in chronological order.
- `semanticLabel`: Names the series and period.
- `width`: Sets the width of the small plot.
- `height`: Sets the height of the small plot.

API: [ApplianceSparkline](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSparkline-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the week button and activate it. A sparkline may be a single reading rather than a series of focus stops.
- **Screen readers.** The adjacent text names the week and gives its first and last counts. Compare it with the description the look gives its sparkline.
- **Direction and type.** The small plot sits beside the week’s reading. Check the direction of the line and the larger text separately.
