# Stat tile in Hologram

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hologram.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hologram.md) for a small number beside a name.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read the week's figures

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    HologramStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: HologramStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    HologramStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: HologramStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    HologramStat(
      label: 'Focus time this week',
      value: '15h 45m',
      comparison: 'Goal 20h',
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: LayoutBuilder(
      // A row of tiles where they fit, else one under another.
      builder: (context, box) => box.maxWidth < 520
          ? SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    tile,
                  ],
                ],
              ),
            )
          // One row's tiles as tall as its tallest.
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
  const HologramApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure measures.
- `value`: The figure, as written.
- `change`: How far it moved ("8%"), with `trend`.
- `trend`: Which way it moved; needed with `change`.
- `increaseIsPositive`: Whether a rise is good news; false for costs and errors.
- `comparison`: What the change is against ("vs last week").
- `footnote`: Small print under it.
- `history`: Its past values, oldest first, drawn as a sparkline.
- `historySummary`: The history in words, for a screen reader ("rising for five days").
- `onPressed`: Called on a tap: the tile opens what it sums up. Null, not a target.
- `style`: Overrides, over `HologramThemeData.statStyle`: its light (`sideColor`), the figure (`foregroundColor`, `textStyle`) and `padding`.

API: [HologramStat](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
