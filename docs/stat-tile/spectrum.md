# Stat tile in Adobe Spectrum

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [Line chart](https://wenkaifan0720.github.io/flutter_design_systems/docs/line-chart/spectrum.md) for how a figure came about.
- [Description list](https://wenkaifan0720.github.io/flutter_design_systems/docs/description-list/spectrum.md) for many facts of one thing.
- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/spectrum.md) for a small number beside a name.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read the week's figures

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      SpectrumStat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: SpectrumStatTrend.up,
        comparison: 'vs last month',
      ),
      SpectrumStat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: SpectrumStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      SpectrumStat(
        label: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ReadWeeklyFigures()),
  ),
);
```

## Parameters

- `label`: The label.
- `value`: The number as text.
- `change`: How much it changed, without a sign.
- `trend`: Whether it went up, went down or stayed the same.
- `increaseIsPositive`: Whether more is good; false for costs or errors.
- `comparison`: What the `change` is compared with, such as "than last week".
- `footnote`: A note below it.
- `history`: The earlier values, with the oldest first, for a small chart.
- `historySummary`: A sentence about the `history`, for a screen reader.

API: [SpectrumStat](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumStat-class.html)

## Shared behaviour

- **Keyboard and focus.** A tile takes no focus. One that opens something is a button.
- **Screen readers.** Each tile is read as one sentence, such as "Revenue, $12,400, up 12%, vs last month". A change has a sign or an arrow, so that it isn’t told by colour alone.
- **Direction and type.** In right-to-left text the first tile is at the right. Names and comparisons wrap, and a figure gets smaller where it doesn’t fit.
