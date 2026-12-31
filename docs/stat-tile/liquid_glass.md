# Stat tile in Liquid Glass

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/liquid_glass.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/liquid_glass.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/liquid_glass.md) for a small number beside a name.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read the week's figures

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    GlassStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
    ),
    GlassStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    GlassStat(label: 'Focus time', value: '15h 45m', footnote: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: _tiles,
              )
            : RawStatGroup(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      for (final tile in _tiles) Expanded(child: tile),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the figure is ("Steps today").
- `value`: The figure, written as it is read ("8,412").
- `change`: How much it moved, without a sign ("12 %"); null: no move shown.
- `trend`: Which way it moved; given with `change`.
- `increaseIsPositive`: Whether a rise is good news, a green arrow; false for a figure where less is better.
- `comparison`: What it is measured against, after `change` ("more than last week").
- `history`: Its recent values, oldest first and now last, drawn as a thin line at the end; null: none.
- `historySummary`: What `history` shows, in text for a screen reader, such as "rising all week".
- `footnote`: A line under the rest ("Updated 5 min ago"); null: none.
- `onPressed`: Called after a tap, Enter or Space; the stat is a button when it is set.

API: [GlassStat](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
