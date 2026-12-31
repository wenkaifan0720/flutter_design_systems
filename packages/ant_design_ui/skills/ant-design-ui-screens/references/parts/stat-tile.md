# Stat tile: `AntStatistic`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`AntLineChart`](line-chart.md) for how a figure came about.
- [`AntDescriptions`](description-list.md) for many facts of one thing.
- [`AntBadge`](badge.md) for a small number beside a name.

## How it is made

`AntStatistic(…)`

- `required String title`: The title.
- `required String value`: The number as text.
- `Widget? prefix`: What is before the number, such as an icon or a currency.
- `Widget? suffix`: Something after the number, such as a unit.
- `String? change`: How much it changed, without a sign.
- `AntTrend? trend`: Whether it went up, went down or stayed the same.
- `bool increaseIsPositive = true`: Whether more is better; false for costs or errors.
- `String? comparison`: What the `change` is compared with, such as "than last week".
- `Widget? child`: What is below the number, such as an `AntSparkline` of the last values.

Has to be true: `change == null || trend != null`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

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
```
