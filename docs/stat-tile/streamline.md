# Stat tile in Streamline

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/streamline.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/streamline.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/streamline.md) for a small number beside a name.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read the week's figures

```dart
import 'package:streamline_ui/streamline_ui.dart';

// Three tiles in a row: a figure too wide for its tile's window is set
// smaller to fit.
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
          child: StreamlineStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: StreamlineStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: StreamlineStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: StreamlineStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: StreamlineStat(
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
  const StreamlineApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What it counts, printed above in capitals.
- `value`: The figure, lit behind an instrument's glass; a unit after it is set smaller. Too wide for its tile, it steps down to fit.
- `change`: How much it moved, unsigned.
- `trend`: Which way it moved: up, down or flat; up and down bring an arrow.
- `increaseIsPositive`: Whether a rise is good news: it picks the change's ink, jade for good and red for bad.
- `comparison`: What it moved against ("vs last week").
- `footnote`: A note under it.
- `history`: Its recent values, oldest first, traced in ink under it.
- `historySummary`: What the trace says, for a screen reader.

API: [StreamlineStat](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
