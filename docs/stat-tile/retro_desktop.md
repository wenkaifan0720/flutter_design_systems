# Stat tile in Retro Desktop

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/retro_desktop.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/retro_desktop.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/retro_desktop.md) for a small number beside a name.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read the week's figures

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// Three tiles on one baseline: a row lines the figures up even where a name
// wraps.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 16,
      children: [
        Expanded(
          child: RetroDesktopStat(
            label: 'Revenue',
            value: r'$12,400',
            delta: '12%',
            detail: 'vs last month',
          ),
        ),
        Expanded(
          child: RetroDesktopStat(
            label: 'Refunds',
            value: r'$310',
            delta: '25%',
            deltaUp: false,
            deltaGood: true,
            detail: 'vs last month',
          ),
        ),
        Expanded(
          child: RetroDesktopStat(
            label: 'Focus time',
            value: '15h 45m',
            valueParts: [
              RawStatValuePart('15'),
              RawStatValuePart.unit('h'),
              RawStatValuePart(' 45'),
              RawStatValuePart.unit('m'),
            ],
            detail: 'this week',
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure is ("Revenue"); a screen reader hears it as the name.
- `value`: The figure as it is read ("$12,400").
- `valueParts`: The figure as runs of digits and units, so the units are set smaller ("15", "h", " 45", "m").
- `delta`: How much it moved, without a sign ("12%").
- `deltaUp`: Whether it went up.
- `deltaGood`: Whether the move is good; null, a rise is good. True for a fall where lower is better.
- `detail`: What it is measured against ("vs last month").
- `footnote`: A line under it ("Updated 5 min ago").
- `history`: Earlier values, drawn as a sparkline and heard as historySummary.

API: [RetroDesktopStat](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
