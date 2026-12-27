# Stat tile in Backlit

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/backlit.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/backlit.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/backlit.md) for a small number beside a name.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Read the week's figures

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    BacklitStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: BacklitStatTrend.up,
      comparison: 'vs last month',
    ),
    BacklitStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: BacklitStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    BacklitStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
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
  const BacklitApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What it counts.
- `value`: The figure, as words.
- `change`: How much it moved, as words, unsigned.
- `trend`: Which way it moved.
- `increaseIsPositive`: Whether a rise is good news (time billed) or bad (time lost).
- `comparison`: What it moved against ("vs last week").
- `footnote`: A note under it.
- `history`: Its recent values, oldest first, drawn as a line.
- `historySummary`: What the line says, for a screen reader.

API: [BacklitStat](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
