# Stat tile in Terminal

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/terminal.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/terminal.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/terminal.md) for a small number beside a name.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Read the week's figures

```dart
import 'package:terminal_ui/terminal_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    TermStat(
      label: 'Revenue',
      value: r'$12,400',
      delta: '12%',
      detail: 'vs last month',
    ),
    TermStat(
      label: 'Refunds',
      value: r'$310',
      delta: '25%',
      deltaUp: false,
      deltaGood: true,
      detail: 'vs last month',
    ),
    TermStat(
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
  const TermApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What it is.
- `value`: The figure as text, with its unit.
- `valueParts`: The figure in pieces, so that its units can be grey; null shows `value`.
- `delta`: How much it changed, as text without a sign.
- `deltaUp`: Whether it went up.
- `deltaGood`: Whether the change is good, which sets its colour; null takes `deltaUp`.
- `detail`: What the change is compared with, such as "vs last month".
- `footnote`: A small text at the bottom.
- `history`: The figure over time, the oldest first, as a small chart.

API: [TermStat](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
