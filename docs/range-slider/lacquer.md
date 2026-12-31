# Range slider in Art Deco

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/lacquer.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/lacquer.md) for a first and a last day.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Choose a price range

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const LacquerRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LacquerRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          onChanged: (next) => setState(() => prices = next),
          valueText: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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

  var prices = const LacquerRangeValues(20, 60);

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
    final t = context.lacquerTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 20),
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
                            ? t.colors.accent
                            : t.colors.lineStrong,
                      ),
                    ),
                ],
              ),
            ),
          ),
          LacquerRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            valueText: (price) => '\$${price.round()}',
            onChanged: (next) => setState(() => prices = next),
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
  const LacquerApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: The start and the end of the range.
- `onChanged`: Called with the new range while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: The number of steps; when null, any value can be chosen.
- `minGap`: The least distance between the two values.
- `onChangeStart`: Called with the range when the user starts to change it.
- `onChangeEnd`: Called with the range when a drag ends, such as to save it.
- `valueText`: Writes a value for a screen reader; as a percentage of the range when null.
- `startLabel`: The name of the lower knob for a screen reader; one in the app's language when null.
- `endLabel`: The name of the upper knob for a screen reader; one in the app's language when null.

API: [LacquerRangeSlider](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Each end is a Tab stop, and the arrow keys move it by a step.
- **Screen readers.** Each end is read with a name and its value. Give the value words where a number says too little, such as "40 euros".
- **Direction and type.** The lowest value stands at the reading start, on the right in right-to-left text.
