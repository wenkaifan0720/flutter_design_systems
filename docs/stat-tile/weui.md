# Stat tile in WeUI

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/weui.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/weui.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/weui.md) for a small number beside a name.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Read the week's figures

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    WeStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: WeStatTrend.up,
      comparison: 'vs last month',
    ),
    WeStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: WeStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    WeStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: LayoutBuilder(
        // A row of tiles where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 28,
                children: _tiles,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [for (final tile in _tiles) Expanded(child: tile)],
              ),
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: The label.
- `value`: The number as text.
- `change`: How much it changed, without a sign.
- `trend`: Whether it went up, went down or stayed the same.
- `increaseIsPositive`: Whether more is good; false for costs or errors.
- `comparison`: What the `change` is compared with, such as "than last week".
- `footnote`: A note below it.
- `history`: The earlier values, with the oldest first, for a small chart.
- `historySummary`: A sentence about the `history`, for a screen reader.

API: [WeStat](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
