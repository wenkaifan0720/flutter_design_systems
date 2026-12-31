# Stat tile in Material 3 Expressive

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/material_expressive.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/material_expressive.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material_expressive.md) for a small number beside a name.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read the week's figures

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static final _stats = [
    ExpressiveStat(
      label: const Text('Revenue'),
      value: 12400,
      format: (_) => r'$12,400',
      change: '12%',
      trend: ExpressiveTrend.up,
      supporting: const Text('vs last month'),
    ),
    ExpressiveStat(
      label: const Text('Refunds'),
      value: 310,
      format: (_) => r'$310',
      change: '25%',
      trend: ExpressiveTrend.down,
      increaseIsPositive: false,
      supporting: const Text('vs last month'),
    ),
    ExpressiveStat(
      label: const Text('Focus time'),
      value: 15.5,
      fractionDigits: 1,
      unit: ' h',
      supporting: const Text('this week'),
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? Column(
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
  const ExpressiveApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the number is.
- `value`: The number.
- `format`: Writes the number; in the user's language when null.
- `unit`: The unit after the number, with its space, such as `' h'`.
- `change`: How much it changed, without a sign, such as `'12%'`.
- `trend`: Whether it went up, went down or stayed the same.
- `increaseIsPositive`: Whether more is good; false for costs or errors.
- `supporting`: A line below the number, such as what it is compared with.
- `footnote`: A note below it.
- `history`: The earlier values, with the oldest first, for a small chart.

API: [ExpressiveStat](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
