# Stat tile: `AuroraStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`AuroraLineChart`](line-chart.md) for how a figure came about.
- [`AuroraDescriptionList`](description-list.md) for many facts of one thing.
- [`AuroraBadge`](badge.md) for a small number beside a name.

## How it is made

`AuroraStat(…)`

- `required String label`: The name of the number.
- `required String value`: The number as text.
- `String? change`: How much it has changed, without a plus or a minus: those come from `trend`.
- `AuroraStatTrend? trend`: Whether it went up or down.
- `bool increaseIsPositive = true`: Whether going up is good; false for costs or errors.
- `String? comparison`: What it is compared with, such as "last week".
- `String? footnote`: A note below it.
- `List<double>? history`: The last values, the oldest first, shown as a line.
- `String? historySummary`: The description of that line for a screen reader.

Has to be true: `change == null || trend != null`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      AuroraStat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: AuroraStatTrend.up,
        comparison: 'vs last month',
      ),
      AuroraStat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: AuroraStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      AuroraStat(
        label: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}
```
