# Stat tile: `ClayStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`ClayLineChart`](line-chart.md) for how a figure came about.
- [`ClayDescriptionList`](description-list.md) for many facts of one thing.
- [`ClayBadge`](badge.md) for a small number beside a name.

## How it is made

`ClayStat(…)`

- `required String label`: What the number is, such as "Revenue".
- `required String value`: The number as a text.
- `List<RawStatValuePart>? valueParts`: The number in pieces, so that its units can be smaller, such as `[RawStatValuePart('15'), RawStatValuePart.unit('h')]`; null shows `value`.
- `String? change`: How much the number changed, as text without a sign, such as "12%".
- `RawStatTrend? trend`: Whether the number went up, went down or stayed; needed with a `change`.
- `bool increaseIsPositive = true`: Whether a rise is good, as for sales, or bad, as for costs.
- `String? comparison`: What the change is compared with, such as "vs last month".
- `List<double>? history`: Earlier values for a small line chart, the oldest first.
- `String? historySummary`: What the small chart shows, for a screen reader, such as "rising for 6 months".
- `String? footnote`: A note at the bottom of the card, such as "Updated 5 min ago".
- `Widget? icon`: An icon before the label.
- `VoidCallback? onPressed`: Called when the card is pressed; null for one that can't be pressed.
- `Color? color`: The colour of the card, such as a pastel colour; null uses that of the theme.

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
import 'package:clay_ui/clay_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    ClayStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    ClayStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    ClayStat(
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
