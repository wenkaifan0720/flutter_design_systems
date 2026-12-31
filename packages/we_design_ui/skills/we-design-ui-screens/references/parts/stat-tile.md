# Stat tile: `WeStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`WeLineChart`](line-chart.md) for how a figure came about.
- [`WeDescriptionList`](description-list.md) for many facts of one thing.
- [`WeBadge`](badge.md) for a small number beside a name.

## How it is made

`WeStat(…)`

- `required String label`: The label.
- `required String value`: The number as text.
- `String? change`: How much it changed, without a sign.
- `WeStatTrend? trend`: Whether it went up, went down or stayed the same.
- `bool increaseIsPositive = true`: Whether more is good; false for costs or errors.
- `String? comparison`: What the `change` is compared with, such as "than last week".
- `String? footnote`: A note below it.
- `List<double>? history`: The earlier values, with the oldest first, for a small chart.
- `String? historySummary`: A sentence about the `history`, for a screen reader.

Has to be true: `change == null || trend != null`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    WeStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: WeStatTrend.up,
      comparison: 'vs last month',
    ),
    WeStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: WeStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    WeStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: LayoutBuilder(
        // A row of tiles where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 28,
                children: _tiles,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [for (final tile in _tiles) Expanded(child: tile)],
              ),
      ),
    ),
  );
}
```
