# Range slider in Terminal

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/terminal.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/terminal.md) for a first and a last day.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Choose a price range

```dart
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const RawRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          onChanged: (next) => setState(() => prices = next),
          semanticFormatterCallback: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('\$${prices.start.round()} – \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

class ShowPrices extends StatefulWidget {
  const ShowPrices({super.key});
  @override
  State<ShowPrices> createState() => _ShowPricesState();
}

class _ShowPricesState extends State<ShowPrices> {
  // How many rooms there are at $0, $5, $10 and so on.
  static const rooms = [
    ...[0, 1, 1, 2, 3, 5, 6, 8, 7, 8, 6],
    ...[5, 5, 4, 3, 3, 2, 1, 1, 1, 0],
  ];

  var prices = const RawRangeValues(20, 60);

  bool inside(int i) => i * 5 >= prices.start && i * 5 <= prices.end;

  int get found {
    var sum = 0;
    for (final (i, count) in rooms.indexed) {
      if (inside(i)) sum += count;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final t = TermTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Large text on a phone: bars and slider get smaller together.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        for (final (i, count) in rooms.indexed)
                          TextSpan(
                            text: ' ▁▂▃▄▅▆▇█'[count],
                            style: TextStyle(
                              color: inside(i) ? t.accent : t.rule,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // A cell more at each end: a handle stands under its own bar.
                SizedBox(
                  width: context.termGrid.cols(rooms.length + 2),
                  child: TermRangeSlider(
                    values: prices,
                    max: 100,
                    divisions: 20,
                    startLabel: 'Minimum price',
                    endLabel: 'Maximum price',
                    onChanged: (next) => setState(() => prices = next),
                    semanticFormatterCallback: (price) => '\$${price.round()}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$found rooms, '
            '\$${prices.start.round()} to \$${prices.end.round()}',
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const TermApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: Lower and upper prices on the track.
- `max`: Largest allowed price.
- `semanticFormatterCallback`: Formats the selected price in dollars.
- `startLabel`: Names the lower price.
- `endLabel`: Names the upper price.
- `onChanged`: Receives the updated bounds.

API: [TermRangeSlider](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
