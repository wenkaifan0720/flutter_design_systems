# Stat tile: `BrutalStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`BrutalLineChart`](line-chart.md) for how a figure came about.
- [`BrutalDescriptionList`](description-list.md) for many facts of one thing.
- [`BrutalBadge`](badge.md) for a small number beside a name.

## How it is made

`BrutalStat(…)`

- `required String label`: The label, such as "Revenue".
- `required String value`: The number as text, such as "\$12,400".
- `List<RawStatValuePart>? valueParts`: The `value` in parts, such as "15", "h", "45", "m", with smaller units; null shows it as one text.
- `String? change`: How much the number has changed, without a sign, such as "12%"; null shows no change.
- `RawStatTrend? trend`: Whether the number went up or down.
- `bool increaseIsPositive = true`: Whether more is better; false for a number such as refunds.
- `String? comparison`: What the number is compared with, such as "vs last month".
- `List<double>? history`: Earlier values for the small chart, the last one being the current; null shows no chart.
- `String? historySummary`: A sentence about the chart for a screen reader, such as "rising for 6 weeks".
- `String? footnote`: A text below all of it, such as "Updated 5 min ago".
- `Widget? icon`: An icon before the label.
- `VoidCallback? onPressed`: Called on a tap; null when it isn't a button.

Has to be true: `change == null || trend != null`.

## Its pieces

`RawStatTrend`: `up`, `down`, `flat`

`RawStatValuePart(text, …)`: A piece of a value, a number or a unit: "15h 45m" has four.

- `String text`: The text.
- `bool isUnit = false`: Whether it is a unit, such as "h" or "%".

`RawStatValuePart.unit(…)`: A unit, for you to draw smaller than the number. Without `isUnit`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:brutal_ui/brutal_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    BrutalStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    BrutalStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    BrutalStat(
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
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _stats,
              )
            : RawStatGroup(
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
