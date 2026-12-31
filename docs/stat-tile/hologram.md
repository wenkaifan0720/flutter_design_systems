# Stat tile in Hologram

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/hologram.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/hologram.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hologram.md) for a small number beside a name.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read the week's figures

```dart
import 'package:hologram_ui/hologram_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    HologramStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: HologramStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    HologramStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: HologramStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    HologramStat(
      label: 'Focus time this week',
      value: '15h 45m',
      comparison: 'Goal 20h',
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
            : HologramStatGroup(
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
  const HologramApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the number is.
- `value`: The number, as text.
- `change`: How much it changed, such as "8%".
- `trend`: Whether it went up or down.
- `increaseIsPositive`: Whether going up is good, in green; use false for costs or errors.
- `comparison`: What the change is compared with, such as "vs last week".
- `footnote`: A small text below.
- `history`: The earlier values, the oldest first, shown as a small line.
- `historySummary`: What a screen reader says for the `history`, such as "rising for five days".
- `onPressed`: Called on a tap; null for one that can't be tapped.
- `style`: Its style, over `HologramThemeData.statStyle`.

API: [HologramStat](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
