# Stat tile: `MinimalStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) for how a figure came about.
- [`MinimalDescriptionList`](description-list.md) for many facts of one thing.
- [`MinimalBadge`](badge.md) for a small number beside a name.

## How it is made

`MinimalStat(…)`

- `required String label`: The label, shown in capitals.
- `required String value`: The value as text, such as `23/28`.
- `String? delta`: How much it changed, as text such as `12%`.
- `bool deltaUp = true`: Whether it went up.
- `bool? deltaGood`: Whether the change is good, which makes it green, or else red.
- `String? detail`: A note after the change, such as `vs last week`.
- `Widget? icon`: An icon beside the label.
- `MinimalTone? tone`: What the value means, which gives it its colour; null is the text colour.
- `List<double>? spark`: Earlier values, drawn as a small line below.
- `List<RawStatValuePart>? valueParts`: The value in parts, so that its units are smaller.
- `String? footnote`: A last line, such as `Updated 5 min ago`.
- `String? historySummary`: What a screen reader reads for the line of `spark`, such as `rising for 6 weeks`.
- `bool large = false`: Whether the value is larger, for the most important one of a page.
- `double weight = 1`: Its share of the width in a `MinimalStatRow.joined`.
- `bool selected = false`: Whether it is the selected one, such as the current filter.
- `VoidCallback? onPressed`: Called when pressed; null for one that can't be pressed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

`RawStatValuePart(text, …)`: A piece of a value, a number or a unit: "15h 45m" has four.

- `String text`: The text.
- `bool isUnit = false`: Whether it is a unit, such as "h" or "%".

`RawStatValuePart.unit(…)`: A unit, for you to draw smaller than the number. Without `isUnit`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:minimal_ui/minimal_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    MinimalStat(
      label: 'Revenue',
      value: r'$12,400',
      delta: '12%',
      detail: 'vs last month',
    ),
    MinimalStat(
      label: 'Refunds',
      value: r'$310',
      delta: '25%',
      deltaUp: false,
      deltaGood: true,
      detail: 'vs last month',
    ),
    MinimalStat(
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
