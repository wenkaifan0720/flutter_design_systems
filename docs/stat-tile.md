# Stat tile

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge.md) for a small number beside a name.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/stat-tile/cupertino.md).

## Read the week's figures

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    ApplianceStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    ApplianceStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    ApplianceStat(
      label: 'Focus time this week',
      value: '15h 45m',
      valueParts: [
        RawStatValuePart('15'),
        RawStatValuePart.unit('h'),
        RawStatValuePart(' 45'),
        RawStatValuePart.unit('m'),
      ],
      comparison: 'Goal 20h',
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        // A row of tiles on one baseline where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    tile,
                  ],
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: tile),
                  ],
                ],
              ),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure is: Revenue, Refunds, Focus time this week.
- `value`: The figure, written: $12,400.
- `change`: How much it moved, without a sign: 12%. The tile draws the sign and an arrow.
- `trend`: Which way it moved: up, down or flat.
- `increaseIsPositive`: Whether a rise is good; false for Refunds, so its fall shows as good.
- `comparison`: The period it is compared with: vs last month.
- `valueParts`: The figure as runs, its units set smaller on the same baseline: 15h 45m.
- `history`: Recent values, drawn small under the figure; the tile says the figure, not the history.
- `historySummary`: The history's gist for a screen reader: Rising over six months.

API: [ApplianceStat](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
