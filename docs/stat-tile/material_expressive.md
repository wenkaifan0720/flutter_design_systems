# Stat tile in Material 3 Expressive

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material_expressive.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material_expressive.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material_expressive.md) for a small number beside a name.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read the week's figures

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

// Three tiles on one baseline: a row lines the figures up even where a name
// wraps.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 16,
      children: [
        Expanded(
          child: ExpressiveStat(
            label: Text('Revenue'),
            value: 12400,
            format: (_) => r'$12,400',
            change: '12%',
            trend: ExpressiveTrend.up,
            supporting: Text('vs last month'),
          ),
        ),
        Expanded(
          child: ExpressiveStat(
            label: Text('Refunds'),
            value: 310,
            format: (_) => r'$310',
            change: '25%',
            trend: ExpressiveTrend.down,
            increaseIsPositive: false,
            supporting: Text('vs last month'),
          ),
        ),
        Expanded(
          child: ExpressiveStat(
            label: Text('Focus time'),
            value: 15.5,
            fractionDigits: 1,
            unit: ' h',
            supporting: Text('this week'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure is, as a widget.
- `value`: The figure, as a number.
- `format`: Writes the figure ("$12,400"); null, the number in the reader's digits.
- `unit`: A unit set smaller after the figure (" h").
- `change`: How much it moved, without a sign ("12%").
- `trend`: Which way it moved: up, down or flat.
- `increaseIsPositive`: Whether a rise is good; false where lower is better (refunds, errors).
- `supporting`: What it is measured against ("vs last month").
- `footnote`: A line under it ("Updated 5 min ago").
- `history`: Earlier values, drawn as a sparkline and heard as historySummary.

API: [ExpressiveStat](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
