# Stat tile in Mac OS 9

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/mac_os_9.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/mac_os_9.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/mac_os_9.md) for a small number beside a name.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Read the week's figures

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      MacOs9Stat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: MacOs9StatTrend.up,
        comparison: 'vs last month',
      ),
      MacOs9Stat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: MacOs9StatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      MacOs9Stat(
        label: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the number is.
- `value`: The number, written out.
- `change`: By how much it changed, without a sign.
- `trend`: Which way it went.
- `increaseIsPositive`: Whether more is good.
- `comparison`: What it is compared with, such as "than last week".
- `footnote`: A line below it.
- `history`: The numbers before, oldest first, for a small line.
- `historySummary`: What a screen reader says about `history`.

API: [MacOs9Stat](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Stat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
