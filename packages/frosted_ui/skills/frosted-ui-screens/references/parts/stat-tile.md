# Stat tile: `FrostedStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`FrostedLineChart`](line-chart.md) for how a figure came about.
- [`FrostedDescriptionList`](description-list.md) for many facts of one thing.
- [`FrostedBadge`](badge.md) for a small number beside a name.

## How it is made

`FrostedStat(…)`

- `required String label`: What the figure is: Revenue, Refunds, Focus time this week. Set as the tile's eyebrow.
- `required String value`: The figure, written: $12,400.
- `List<RawStatValuePart>? valueParts`: The figure as runs, its units set smaller on the same baseline: 15h 45m.
- `String? change`: How much it moved, without a sign: 12%. The tile draws the sign and an arrow on a tag, green for good news and red for bad.
- `RawStatTrend? trend`: Which way it moved: up, down or flat.
- `bool increaseIsPositive = true`: Whether a rise is good; false for Refunds, so its fall shows as good.
- `String? comparison`: The period it is compared with: vs last month.
- `List<double>? history`: Recent values, drawn as a sparkline in the look's spectrum under the figure; the tile says the figure, not the history.
- `String? historySummary`: The history's gist for a screen reader: Rising over six months.
- `String? footnote`: A line under it all ("Updated 5 min ago").
- `Widget? icon`: A glyph before the label.
- `VoidCallback? onPressed`: Opens what the figure counts: the tile becomes one link that says the same sentence.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    FrostedStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    FrostedStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    FrostedStat(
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
```
