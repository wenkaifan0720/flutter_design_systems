# Range slider: `CivicRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`CivicSlider`](slider.md) for a single value.
- [`CivicDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`CivicRangeSlider(…)`

- `required RawRangeValues values`: The range.
- `required ValueChanged<RawRangeValues>? onChanged`: Called with the new range while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps there are; null for none.
- `double minGap = 0`: The least difference between the two values.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `bool isQuestion = false`: Whether the label is larger, for a question that isn't one of several fields in a form.
- `String Function(double)? valueLabel`: Writes a value, such as "£20", also for a screen reader; a number when null.
- `String Function(String, String)? rangeLabel`: Writes the range from its two values as text; when null, such as "£20 to £60".
- `String? startLabel`: The name of the first handle for a screen reader; in the app's language when null.
- `String? endLabel`: The name of the second handle for a screen reader; in the app's language when null.
- `bool showLimits = true`: Whether `min` and `max` are shown below it.
- `ValueChanged<RawRangeValues>? onChangeStart`: Called with the range when the user starts to change it.
- `ValueChanged<RawRangeValues>? onChangeEnd`: Called with the range when the user is done.

Has to be true: `min < max`.

## Its pieces

`RawRangeValues(start, end)`: The two ends of a range.

- `double start`: The smaller value.
- `double end`: The larger value.

Has to be true: `start <= end`.

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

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
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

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
```
