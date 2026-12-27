# Stat tile in One UI

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/one_ui.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/one_ui.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/one_ui.md) for a small number beside a name.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Read the week's figures

```dart
import 'package:one_design_ui/one_design_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      OneStat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: OneStatTrend.up,
        comparison: 'vs last month',
      ),
      OneStat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: OneStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      OneStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
    ],
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure counts, such as Revenue.
- `value`: The figure, as text.
- `change`: How much it changed, as text without a plus or minus sign.
- `trend`: Whether it went up or down, or stayed the same.
- `increaseIsPositive`: Whether going up is good. When false, a rise is red and a fall is green.
- `comparison`: What the change is measured against, such as "vs last week".
- `footnote`: A note under the figure.
- `history`: Earlier values, oldest first, drawn as a small line.
- `historySummary`: What that line shows, for a screen reader.

API: [OneStat](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
