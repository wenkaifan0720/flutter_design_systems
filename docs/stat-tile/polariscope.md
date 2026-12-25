# Stat tile in Polariscope

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/polariscope.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/polariscope.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/polariscope.md) for a small number beside a name.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Read the week's figures

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

// Three tiles in a row: a figure steps down a whole size where its tile is
// too narrow for it.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(
          child: PolariscopeStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: PolariscopeStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PolariscopeStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: PolariscopeStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PolariscopeStat(
            label: 'Focus time',
            value: '15h 45m',
            comparison: 'this week',
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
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

API: [PolariscopeStat](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
