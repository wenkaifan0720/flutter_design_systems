# Stat tile in Northern Lights

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/northern_lights.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/northern_lights.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/northern_lights.md) for a small number beside a name.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Read the week's figures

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

void main() => runApp(
  const AuroraApp(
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

API: [AuroraStat](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
