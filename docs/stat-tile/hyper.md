# Stat tile in HyperOS

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hyper.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hyper.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hyper.md) for a small number beside a name.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Read the week's figures

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      HyperStat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: HyperStatTrend.up,
        comparison: 'vs last month',
      ),
      HyperStat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: HyperStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      HyperStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
    ],
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: The name of the number.
- `value`: The number as text.
- `change`: How much it has changed, without a plus or a minus: those come from `trend`.
- `trend`: Whether it went up or down.
- `increaseIsPositive`: Whether going up is good; false for costs or errors.
- `comparison`: What it is compared with, such as "last week".
- `footnote`: A note below it.
- `history`: The last values, the oldest first, shown as a line.
- `historySummary`: The description of that line for a screen reader.
- `style`: Its style, over `HyperThemeData.statStyle`: the text, with `HyperStyle.textStyle` for the number, and the space around it.

API: [HyperStat](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
