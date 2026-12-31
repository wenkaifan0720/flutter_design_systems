# Stat tile in Appliance

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/appliance.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/appliance.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/appliance.md) for a small number beside a name.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Read the week's figures

```dart
import 'package:appliance_ui/appliance_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    ApplianceStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    ApplianceStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    ApplianceStat(
      label: 'Focus time this week',
      value: '15h 45m',
      valueParts: [
        RawStatValuePart('15'),
        RawStatValuePart.unit('h'),
        RawStatValuePart(' 45'),
        RawStatValuePart.unit('m'),
      ],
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
            : RawStatGroup(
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
  const ApplianceApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: The label, as "Revenue".
- `value`: The number as text, as "\$12,400".
- `change`: How much it changed, without a sign, as "12%"; null shows no change.
- `trend`: Whether it rose, fell or stayed; needed with `change`.
- `increaseIsPositive`: Whether it is good when the number rises; false for one that should be low, as delays.
- `comparison`: What the change is compared with, as "vs last month".
- `valueParts`: `value` in parts, whose units are smaller, as "15", "h", "45", "m"; null shows `value`.
- `history`: The last values for a small chart, the oldest first; null shows none.
- `historySummary`: The chart as text for a screen reader, as "rising for 6 weeks".

API: [ApplianceStat](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
