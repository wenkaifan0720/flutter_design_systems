# Stat tile in Pixel

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/pixel_art.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/pixel_art.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/pixel_art.md) for a small number beside a name.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read the week's figures

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Three tiles in a row: a figure steps down a whole size where its tile is
// too narrow for it.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(
          child: PixelStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: PixelStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PixelStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: PixelStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PixelStat(
            label: 'Focus time',
            value: '15h 45m',
            comparison: 'this week',
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure is ("Revenue"); a screen reader hears it as the name.
- `value`: The figure as it is read ("$12,400").
- `change`: How much it moved, without a sign ("12%").
- `trend`: Which way it went: up, down or flat.
- `increaseIsPositive`: Whether a rise is good; false where lower is better.
- `comparison`: What it is measured against ("vs last month").
- `footnote`: A line under it ("Updated 5 min ago").
- `history`: Earlier values, drawn as a sparkline and heard as historySummary.

API: [PixelStat](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
