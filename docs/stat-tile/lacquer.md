# Stat tile in Art Deco

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/lacquer.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/lacquer.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/lacquer.md) for a small number beside a name.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Read the week's figures

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    LacquerStat(
      label: 'Revenue',
      value: r'$12,400',
      delta: '12%',
      detail: 'vs last month',
    ),
    LacquerStat(
      label: 'Refunds',
      value: r'$310',
      delta: '25%',
      deltaUp: false,
      deltaGood: true,
      detail: 'vs last month',
    ),
    LacquerStat(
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
  const LacquerApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the number is.
- `value`: The number as text, with its unit.
- `valueParts`: The number in parts, so that a unit can be smaller, as `7`, `h`, ` 45` and `m`; null shows `value`.
- `delta`: How much it changed, as text without a sign.
- `deltaUp`: Whether it went up.
- `deltaGood`: Whether the change is good, which sets its colour; null takes `deltaUp`.
- `detail`: What the change is compared with, such as "vs last month".
- `footnote`: A note below it.
- `history`: Earlier values for a small line chart, the oldest first.

API: [LacquerStat](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile is a readout and takes no focus; a tile that opens a detail is a button.
- **Screen readers.** Each tile is one sentence: its name, then its figure, its change in words and the period it compares with, such as "Revenue, $12,400, up 12%, vs last month". The change never relies on colour alone: it has a sign or an arrow, and words.
- **Direction and type.** In right-to-left text the tiles run from the right; the arrows still point up and down. At 200% text names and comparisons wrap, and a figure shrinks to fit rather than clip.
