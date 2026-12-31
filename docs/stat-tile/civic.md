# Stat tile in Civic

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/civic.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/civic.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/civic.md) for a small number beside a name.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Read the week's figures

```dart
import 'package:civic_ui/civic_ui.dart';

// Units set smaller than the figure, on its baseline.
const _unit = TextStyle(fontSize: 20);

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    CivicKeyFigure(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    CivicKeyFigure(
      label: Text('Refunds'),
      value: Text('6'),
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    CivicKeyFigure(
      label: Text('Focus time this week'),
      value: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '15'),
            TextSpan(text: 'h', style: _unit),
            TextSpan(text: ' 45'),
            TextSpan(text: 'm', style: _unit),
          ],
        ),
      ),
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
                spacing: 24,
                children: _stats,
              )
            : RawStatGroup(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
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
  const CivicApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: What the number counts.
- `value`: The number, such as "1,240".
- `change`: How much it has changed, without a sign, such as "8%"; null shows no change.
- `trend`: Whether it went up, went down or stayed.
- `increaseIsPositive`: Whether it is good when the number goes up; false for something like complaints.
- `comparison`: What it is compared with, such as "vs last year".
- `history`: Earlier values for a small line, the oldest first; null shows none.
- `historySummary`: A text about the line for a screen reader, such as "rising for 6 months".
- `detail`: A line under the number, such as its date and source.
- `semanticLabel`: The name for a screen reader; the text of `label` when null.
- `semanticValue`: What a screen reader says for `value`; its text when null.
- `onPressed`: Called when pressed.

API: [CivicKeyFigure](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicKeyFigure-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
