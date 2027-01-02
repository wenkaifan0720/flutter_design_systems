# Range slider in IBM Carbon

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/carbon.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/carbon.md) for a first and a last day.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a price range

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          valueText: (v) => '\$${v.round()}',
          onChanged: (next) => setState(() => prices = next),
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Show bars above the track

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    final t = context.carbonTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 10),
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
                            ? t.colors.interactive
                            : t.colors.borderSubtle01,
                      ),
                    ),
                ],
              ),
            ),
          ),
          CarbonRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            showRange: false,
            showInput: false,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            valueText: (v) => '\$${v.round()}',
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
  const CarbonApp(
    home: Center(child: ShowPrices()),
  ),
);
```

## Parameters

- `values`: The two values.
- `onChanged`: Called with the new values while a thumb moves; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: How many steps there are between `min` and `max`; null allows any value.
- `minGap`: How far apart the two values stay at least.
- `labelText`: The label above it.
- `showRange`: Whether `min` and `max` show at the ends, where there is room.
- `showInput`: Whether there is a field at each end to type the value, where there is room.
- `startLabel`: The name of the lower thumb for a screen reader; null uses `labelText`.
- `endLabel`: The name of the upper thumb for a screen reader; null uses `labelText`.
- `valueText`: Writes a value with its unit, such as "20 minutes", for the ends and for a screen reader; null writes only the number.
- `onChangeStart`: Called with the values when a drag starts.
- `onChangeEnd`: Called with the values when a drag ends, such as to save them.
- `style`: Its style, over `CarbonThemeData.sliderStyle`.

API: [CarbonRangeSlider](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Each end is a Tab stop, and the arrow keys move it by a step.
- **Screen readers.** Each end is read with a name and its value. Give the value words where a number says too little, such as "40 euros".
- **Direction and type.** The lowest value is at the reading start, on the right in right-to-left text.
