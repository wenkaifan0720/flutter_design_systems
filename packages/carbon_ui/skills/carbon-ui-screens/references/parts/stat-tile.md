# Stat tile: `CarbonStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`CarbonLineChart`](line-chart.md) for how a figure came about.
- [`CarbonDescriptionList`](description-list.md) for many facts of one thing.
- [`CarbonBadge`](badge.md) for a small number beside a name.

## How it is made

`CarbonStat(…)`

- `required Widget value`: The number, usually a `Text`.
- `required Widget label`: What the number is, usually a `Text`.
- `Widget? note`: A line below everything, such as "4 more than last year".
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `String? semanticValue`: The number for a screen reader; null uses the text of `value`.
- `String? change`: How much it changed, without a sign, such as "12%".
- `RawStatTrend? trend`: Whether it went up, down or stayed the same.
- `bool increaseIsPositive = true`: Whether going up is good.
- `String? comparison`: What it is compared to, such as "vs last month".
- `List<double>? history`: Earlier values for a small chart, the oldest first; null for no chart.
- `String? historySummary`: What a screen reader reads for the chart, such as "rising for 6 weeks".
- `VoidCallback? onPressed`: Called when pressed; null for a card that isn't a button.

Has to be true: `change == null || trend != null`.

## Its pieces

`RawStatTrend`: `up`, `down`, `flat`

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:carbon_ui/carbon_ui.dart';

// Units set smaller than the figure, on its baseline.
const _unit = TextStyle(fontSize: 20);

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    CarbonStat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    CarbonStat(
      label: Text('Refunds'),
      value: Text('6'),
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    CarbonStat(
      label: Text('Focus time this week'),
      value: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '15'),
            TextSpan(text: 'h', style: _unit),
            TextSpan(text: ' 45'),
            TextSpan(text: 'm', style: _unit),
          ],
        ),
      ),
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
