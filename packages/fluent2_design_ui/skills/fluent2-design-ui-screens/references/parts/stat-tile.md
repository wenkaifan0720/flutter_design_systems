# Stat tile: `Fluent2Stat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`Fluent2LineChart`](line-chart.md) for how a figure came about.
- [`Fluent2DescriptionList`](description-list.md) for many facts of one thing.
- [`Fluent2Badge`](badge.md) for a small number beside a name.

## How it is made

`Fluent2Stat(…)`

- `required Widget label`: What the number is.
- `required Widget value`: The number as text, such as "1,284".
- `Widget? unit`: The unit after the number, such as "GB".
- `Fluent2StatDelta? delta`: How the number has changed.
- `Widget? caption`: A small text under the number.
- `Widget? icon`: An icon before the label.
- `List<double>? trend`: The last values, for a small chart.
- `Fluent2StatSize size = Fluent2StatSize.medium`: The size of the number.
- `bool framed = true`: Whether it is on a card.
- `VoidCallback? onPressed`: Called when the card is pressed; null makes it a plain card.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2StatDelta(text, …)`: How a number has changed.

- `String text`: The text.
- `Widget? child`: Shown instead of `text`, which still names it for a screen reader.
- `bool up = true`: Whether the number went up; false for down.
- `bool? good`: Whether the change is good, which makes it green instead of red.

`Fluent2StatSize`: `medium`, `large`

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    Fluent2Stat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      delta: Fluent2StatDelta('+12%'),
      caption: Text('vs last month'),
      trend: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
    ),
    Fluent2Stat(
      label: Text('Refunds'),
      value: Text('6'),
      // Fewer refunds are good news.
      delta: Fluent2StatDelta('-25%', up: false, good: true),
      caption: Text('vs last month'),
    ),
    Fluent2Stat(
      label: Text('Focus time this week'),
      value: Text('15.75'),
      unit: Text('h'),
      caption: Text('Goal 20 h'),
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
