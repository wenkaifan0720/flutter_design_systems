# Stat tile: `Win95Stat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`Win95LineChart`](line-chart.md) for how a figure came about.
- [`Win95DescriptionList`](description-list.md) for many facts of one thing.
- [`Win95Badge`](badge.md) for a small number beside a name.

## How it is made

`Win95Stat(…)`

- `required String label`: What the number is.
- `required String value`: The number, written out.
- `String? change`: By how much it changed, without a sign.
- `Win95StatTrend? trend`: Which way it went.
- `bool increaseIsPositive = true`: Whether more is good.
- `String? comparison`: What it is compared with, such as "than last week".
- `String? footnote`: A line below it.
- `List<double>? history`: The numbers before, oldest first, for a small line.
- `String? historySummary`: What a screen reader says about `history`.

Has to be true: `change == null || trend != null`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      Win95Stat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: Win95StatTrend.up,
        comparison: 'vs last month',
      ),
      Win95Stat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: Win95StatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      Win95Stat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
    ],
  );
}
```
