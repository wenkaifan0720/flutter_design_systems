# Stat tile in IBM Carbon

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/carbon.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/carbon.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/carbon.md) for a small number beside a name.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Read the week's figures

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

void main() => runApp(
  const CarbonApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the number is, usually a `Text`.
- `value`: The number, usually a `Text`.
- `change`: How much it changed, without a sign, such as "12%".
- `trend`: Whether it went up, down or stayed the same.
- `increaseIsPositive`: Whether going up is good.
- `comparison`: What it is compared to, such as "vs last month".
- `history`: Earlier values for a small chart, the oldest first; null for no chart.
- `historySummary`: What a screen reader reads for the chart, such as "rising for 6 weeks".
- `note`: A line below everything, such as "4 more than last year".
- `semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `semanticValue`: The number for a screen reader; null uses the text of `value`.
- `onPressed`: Called when pressed; null for a card that isn't a button.

API: [CarbonStat](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
