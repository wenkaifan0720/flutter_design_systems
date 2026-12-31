# Stat tile: `CyberdeckStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`CyberdeckLineChart`](line-chart.md) for how a figure came about.
- [`CyberdeckDescriptionList`](description-list.md) for many facts of one thing.
- [`CyberdeckBadge`](badge.md) for a small number beside a name.

## How it is made

`CyberdeckStat(…)`

- `required String label`: What the number is.
- `required String value`: The number as text.
- `List<RawStatValuePart>? valueParts`: The number in pieces, with smaller units, such as "15", "h", " 45" and "m"; null shows `value`.
- `String? change`: How much it changed, without a sign, such as "12%".
- `RawStatTrend? trend`: Whether it went up or down, for `change`.
- `bool increaseIsPositive = true`: Whether up is good.
- `String? comparison`: What the change is compared with, such as "vs last month".
- `List<double>? history`: Earlier values for a small line, the oldest first.
- `String? historySummary`: What the line shows, for a screen reader, such as "rising for 6 months".
- `String? footnote`: A line at the bottom, such as "Updated 5 min ago".
- `bool hero = false`: Whether it is the most important number of a page, as `CyberdeckCard.hero`.
- `VoidCallback? onPressed`: Called when the card is pressed; null for a card that can't be.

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
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    CyberdeckStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    CyberdeckStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    CyberdeckStat(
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
