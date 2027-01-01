# Stat tile: `GlassStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`GlassLineChart`](line-chart.md) for how a figure came about.
- [`GlassDescriptionList`](description-list.md) for many facts of one thing.
- [`GlassBadge`](badge.md) for a small number beside a name.

## How it is made

`GlassStat(…)`

- `required String label`: What the figure is ("Steps today").
- `required String value`: The figure, written as it is read ("8,412").
- `String? change`: How much it moved, without a sign ("12 %"); null: no move shown.
- `RawStatTrend? trend`: Which way it moved; given with `change`.
- `bool increaseIsPositive = true`: Whether a rise is good news, a green arrow; false for a figure where less is better.
- `String? comparison`: What it is measured against, after `change` ("more than last week").
- `List<double>? history`: Its recent values, oldest first and now last, drawn as a thin line at the end; null: none.
- `String? historySummary`: What `history` shows, in text for a screen reader, such as "rising all week".
- `String? footnote`: A line under the rest ("Updated 5 min ago"); null: none.
- `bool shadow = true`: Whether the soft shadow lies under its card.
- `EdgeInsetsGeometry? padding`: The room between the card's edge and what it says; 18 all round when null, and 12 with a Mac's sizes (`GlassDevice`).
- `VoidCallback? onPressed`: Called after a tap, Enter or Space; the stat is a button when it is set.
- `bool enabled = true`: Whether it can be used: at half its strength when not, and it takes no press.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `change == null || trend != null`.

## Its pieces

`RawStatTrend`: `up`, `down`, `flat`

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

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
```
