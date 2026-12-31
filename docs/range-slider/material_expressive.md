# Range slider in Material 3 Expressive

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/material_expressive.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/material_expressive.md) for a first and a last day.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Choose a price range

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  double low = 20;
  double high = 60;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpressiveRangeSlider(
          start: low,
          end: high,
          max: 100,
          steps: 19,
          startSemanticLabel: 'Minimum price',
          endSemanticLabel: 'Maximum price',
          onChanged: (start, end) => setState(() {
            low = start;
            high = end;
          }),
          valueLabel: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('From \$${low.round()} to \$${high.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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

  var prices = (start: 20.0, end: 60.0);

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
    final t = context.expressiveTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 6),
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
                        color: inside(i)
                            ? t.colors.primary
                            : t.colors.secondaryContainer,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ExpressiveRangeSlider(
            start: prices.start,
            end: prices.end,
            max: 100,
            steps: 19,
            startSemanticLabel: 'Minimum price',
            endSemanticLabel: 'Maximum price',
            onChanged: (start, end) =>
                setState(() => prices = (start: start, end: end)),
            valueLabel: (price) => '\$${price.round()}',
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
  const ExpressiveApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `start`: The lower value of the range.
- `end`: The higher value of the range.
- `max`: The value at the end.
- `valueLabel`: Writes a value, for a screen reader and above its handle while it moves.
- `startSemanticLabel`: The name of the lower handle for a screen reader.
- `endSemanticLabel`: The name of the higher handle for a screen reader.
- `onChanged`: Called with both values while they change; null disables it.

API: [ExpressiveRangeSlider](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Each end is a Tab stop, and the arrow keys move it by a step.
- **Screen readers.** Each end is read with a name and its value. Give the value words where a number says too little, such as "40 euros".
- **Direction and type.** The lowest value stands at the reading start, on the right in right-to-left text.
