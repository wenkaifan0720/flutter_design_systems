# Range slider: `LedgerRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`LedgerSlider`](slider.md) for a single value.
- [`LedgerDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`LedgerRangeSlider(…)`

- `required Widget label`: The label above it.
- `required LedgerRangeValues values`: The range.
- `required ValueChanged<LedgerRangeValues>? onChanged`: Called with the new range; null disables it.
- `ValueChanged<LedgerRangeValues>? onChangeEnd`: Called when a drag or a key press is over.
- `double min = 0`: The least value.
- `double max = 1`: The greatest value.
- `int? divisions`: How many steps there are; null for any value.
- `double minGap = 0`: The least distance between the two values.
- `String Function(double)? format`: Writes a value, such as an amount; null writes only the number.
- `String? unit`: The unit after the values, such as "days".
- `String? startLabel`: The name of the lower thumb for a screen reader; null takes one in the app's language.
- `String? endLabel`: The name of the upper thumb for a screen reader; null takes one in the app's language.

Has to be true: `min < max`; `divisions == null || divisions > 0`; `minGap >= 0`.

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});
  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const LedgerRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          label: Text('Price'),
          onChanged: (next) => setState(() => prices = next),
          format: (price) => '\$${price.round()}',
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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

  var prices = const LedgerRangeValues(20, 60);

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
    final t = context.ledgerTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: const EdgeInsets.symmetric(horizontal: 12),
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
                        color: inside(i) ? t.accent : t.hairline,
                      ),
                    ),
                ],
              ),
            ),
          ),
          LedgerRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            label: Text('Price'),
            format: (price) => '\$${price.round()}',
            onChanged: (next) => setState(() => prices = next),
          ),
          const SizedBox(height: 12),
          Text('$found rooms'),
        ],
      ),
    );
  }
}
```
