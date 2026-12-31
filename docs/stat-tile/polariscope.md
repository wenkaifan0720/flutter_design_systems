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

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    PolariscopeStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: PolariscopeStatTrend.up,
      comparison: 'vs last month',
    ),
    PolariscopeStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: PolariscopeStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    PolariscopeStat(
      label: 'Focus time',
      value: '15h 45m',
      comparison: 'this week',
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _stats,
              )
            : PolariscopeStatGroup(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final stat in _stats) Expanded(child: stat),
                    ],
                  ),
                ),
              ),
      ),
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

- `label`: The label.
- `value`: The number, as text.
- `change`: How much it changed, without a sign.
- `trend`: Whether it went up, went down or stayed the same.
- `increaseIsPositive`: Whether more is good; false for costs or errors.
- `comparison`: What the change is compared with, as "vs last week".
- `footnote`: A note below it.
- `history`: The earlier values, with the oldest first, for a small chart.
- `historySummary`: A sentence about the `history`, for a screen reader.

API: [PolariscopeStat](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
