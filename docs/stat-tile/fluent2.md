# Stat tile in Fluent 2

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/fluent2.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/fluent2.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md) for a small number beside a name.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read the week's figures

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    Fluent2Stat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      delta: Fluent2StatDelta('+12%'),
      caption: Text('vs last month'),
      trend: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
    ),
    Fluent2Stat(
      label: Text('Refunds'),
      value: Text('6'),
      // Fewer refunds are good news.
      delta: Fluent2StatDelta('-25%', up: false, good: true),
      caption: Text('vs last month'),
    ),
    Fluent2Stat(
      label: Text('Focus time this week'),
      value: Text('15.75'),
      unit: Text('h'),
      caption: Text('Goal 20 h'),
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        // A row of tiles on one baseline where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    tile,
                  ],
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: tile),
                  ],
                ],
              ),
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure is: Revenue, Refunds, Focus time this week; a Text is what a screen reader names it.
- `value`: The figure, written: $12,400. It shrinks to fit a narrow tile, its baseline with it.
- `unit`: A unit after the figure, set smaller in body1: h, GB.
- `delta`: The change: its words with their sign (+12%), up or down, and whether that is good (good: true for Refunds' fall). A tint badge in success's green or danger's red with its arrow; a screen reader hears up or down.
- `caption`: A quiet line under the figure: vs last month, Goal 20 h.
- `trend`: Recent values, drawn as a sparkline at the foot; the tile says the figure, not the trend.
- `size`: medium (title1) for a tile in a row, large (largeTitle) for the one lead figure of a view.
- `onPressed`: Opens what it counts: the card is a button that says the same sentence.

API: [Fluent2Stat](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Stat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
