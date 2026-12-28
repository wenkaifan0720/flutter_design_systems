# Stat tile

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge.md) for a small number beside a name.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cupertino.md).

## Read the week's figures

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      AntStatistic(
        title: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: AntTrend.up,
        comparison: 'vs last month',
      ),
      AntStatistic(
        title: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: AntTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      AntStatistic(
        title: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `title`: What it counts.
- `value`: The figure in words.
- `prefix`: What stands before the figure: a sign, a currency.
- `suffix`: What stands after it: a unit.
- `change`: How much it moved, without a sign: the arrow comes from `trend`.
- `trend`: Which way it moved.
- `increaseIsPositive`: Whether more is good: false for costs, faults, waiting.
- `comparison`: What it moved against.
- `child`: What stands under the figure, such as an `AntSparkline` of its last values.

API: [AntStatistic](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntStatistic-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
