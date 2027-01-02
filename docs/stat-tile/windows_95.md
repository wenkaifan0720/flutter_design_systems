# Stat tile in Windows 95

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/windows_95.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/windows_95.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/windows_95.md) for a small number beside a name.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Read the week's figures

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      Win95Stat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: Win95StatTrend.up,
        comparison: 'vs last month',
      ),
      Win95Stat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: Win95StatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      Win95Stat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
    ],
  );
}

void main() => runApp(
  const Win95App(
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

API: [Win95Stat](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Stat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
