# Range slider in Civic

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/civic.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/civic.md) for a first and a last day.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a price range

Tab reaches each end in turn; the arrow keys move it a step.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  RawRangeValues prices = const RawRangeValues(40, 120);

  @override
  Widget build(BuildContext context) => CivicRangeSlider(
    labelText: 'Price',
    values: prices,
    max: 200,
    divisions: 20,
    valueLabel: (price) => '\$${price.round()}',
    onChanged: (next) => setState(() => prices = next),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

Tab reaches each end in turn; the arrow keys move it a step.

```dart
import 'package:civic_ui/civic_ui.dart';

class ShowPrices extends StatefulWidget {
  const ShowPrices({super.key});
  @override
  State<ShowPrices> createState() => _ShowPricesState();
}

class _ShowPricesState extends State<ShowPrices> {
  // How many rooms there are from $0 to $5, from $5 to $10 and so on.
  static const rooms = [
    ...[1, 1, 2, 3, 5, 6, 8, 7, 8, 6],
    ...[5, 5, 4, 3, 3, 2, 1, 1, 1, 0],
  ];

  var prices = const RawRangeValues(20, 60);

  bool inside(int i) => i * 5 >= prices.start && i * 5 < prices.end;

  int get found {
    var sum = 0;
    for (final (i, count) in rooms.indexed) {
      if (inside(i)) sum += count;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              height: 64,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  for (final (i, count) in rooms.indexed)
                    Expanded(
                      child: Container(
                        height: 8.0 * count,
                        color: inside(i) ? t.action : t.rule,
                      ),
                    ),
                ],
              ),
            ),
          ),
          CivicRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            showLimits: false,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            valueLabel: (price) => '\$${price.round()}',
            onChanged: (next) => setState(() => prices = next),
          ),
          const SizedBox(height: 12),
          Text('$found rooms'),
        ],
      ),
    );
  }
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: The range.
- `onChanged`: Called with the new range while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: How many steps there are; null for none.
- `labelText`: The label.
- `valueLabel`: Writes a value, such as "£20", also for a screen reader; a number when null.

API: [CivicRangeSlider](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Each end is a Tab stop, and the arrow keys move it by a step.
- **Screen readers.** Each end is read with a name and its value. Give the value words where a number says too little, such as "40 euros".
- **Direction and type.** The lowest value stands at the reading start, on the right in right-to-left text.
