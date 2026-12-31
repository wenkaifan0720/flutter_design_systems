# Stat tile: `PixelStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`PixelLineChart`](line-chart.md) for how a figure came about.
- [`PixelDescriptionList`](description-list.md) for many facts of one thing.
- [`PixelBadge`](badge.md) for a small number beside a name.

## How it is made

`PixelStat(…)`

- `required String label`: The label.
- `required String value`: The number as text.
- `String? change`: How much it changed, without a sign.
- `PixelStatTrend? trend`: Whether it went up, went down or stayed the same.
- `bool increaseIsPositive = true`: Whether more is good; false for costs or errors.
- `String? comparison`: What the `change` is compared with, such as "than last week".
- `String? footnote`: A note below it.
- `List<double>? history`: The earlier values, with the oldest first, for a small chart.
- `String? historySummary`: A sentence about the `history`, for a screen reader.

## Its pieces

`PixelStatGroup(…)`: Shows the numbers of the `PixelStat`s in it in one size, that of the number that has to be smallest.

- `required Widget child`: The stats, such as a `Row` of them.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    PixelStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: PixelStatTrend.up,
      comparison: 'vs last month',
    ),
    PixelStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: PixelStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    PixelStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _stats,
              )
            : PixelStatGroup(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final stat in _stats) Expanded(child: stat),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}
```
