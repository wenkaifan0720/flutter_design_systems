# Stat tile in Keycap

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/keycap.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/keycap.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/keycap.md) for a small number beside a name.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Read the week's figures

```dart
import 'package:keycap_ui/keycap_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    KeycapStat(
      label: 'Revenue',
      value: r'$12,400',
      delta: '12%',
      detail: 'vs last month',
    ),
    KeycapStat(
      label: 'Refunds',
      value: r'$310',
      delta: '25%',
      deltaUp: false,
      deltaGood: true,
      detail: 'vs last month',
    ),
    KeycapStat(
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
  const KeycapApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the number is.
- `value`: The number as a text, such as "7h 45m".
- `valueParts`: The number in pieces, so that its units are smaller, such as the "h" and the "m" of "7h 45m"; null shows `value`.
- `delta`: How much it changed, such as "12%", without a sign.
- `deltaUp`: Whether it went up.
- `deltaGood`: Whether the change is good, which decides its colour.
- `detail`: What the change is compared with, such as "vs last month", or another short text about the number.
- `footnote`: A text below everything, such as "Updated 5 min ago".
- `history`: The values over time, the oldest first, for a small line chart.

API: [KeycapStat](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
