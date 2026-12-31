# Stat tile: `RetroDesktopStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`RetroDesktopLineChart`](line-chart.md) for how a figure came about.
- [`RetroDesktopDescriptionList`](description-list.md) for many facts of one thing.
- [`RetroDesktopBadge`](badge.md) for a small number beside a name.

## How it is made

`RetroDesktopStat(…)`

- `required String label`: What the number is.
- `required String value`: The number as text, such as "7h 45m".
- `List<RawStatValuePart>? valueParts`: The number in pieces, to make a unit smaller; null writes `value`.
- `String? delta`: How much it changed, such as "12%".
- `bool deltaUp = true`: Whether it went up.
- `String? detail`: What the change is compared with, such as "vs last month".
- `String? footnote`: A small text at the bottom, such as "Updated 5 min ago".
- `List<double>? history`: Earlier values, the oldest first, for a small line chart.
- `String? historySummary`: What `history` shows, such as "rising for 6 weeks", for a screen reader.

## Its pieces

`RawStatValuePart(text, …)`: A piece of a value, a number or a unit: "15h 45m" has four.

- `String text`: The text.
- `bool isUnit = false`: Whether it is a unit, such as "h" or "%".

`RawStatValuePart.unit(…)`: A unit, for you to draw smaller than the number. Without `isUnit`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    RetroDesktopStat(
      label: 'Revenue',
      value: r'$12,400',
      delta: '12%',
      detail: 'vs last month',
    ),
    RetroDesktopStat(
      label: 'Refunds',
      value: r'$310',
      delta: '25%',
      deltaUp: false,
      detail: 'vs last month',
    ),
    RetroDesktopStat(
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
```
