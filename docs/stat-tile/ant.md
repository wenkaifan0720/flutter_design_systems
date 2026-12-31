# Stat tile in Ant Design

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/ant.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/ant.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/ant.md) for a small number beside a name.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Read the week's figures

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

void main() => runApp(
  const AntApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `title`: The title.
- `value`: The number as text.
- `prefix`: What is before the number, such as an icon or a currency.
- `suffix`: Something after the number, such as a unit.
- `change`: How much it changed, without a sign.
- `trend`: Whether it went up, went down or stayed the same.
- `increaseIsPositive`: Whether more is better; false for costs or errors.
- `comparison`: What the `change` is compared with, such as "than last week".
- `child`: What is below the number, such as an `AntSparkline` of the last values.

API: [AntStatistic](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntStatistic-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
