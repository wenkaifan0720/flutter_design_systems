# Range slider: `PixelRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`PixelSlider`](slider.md) for a single value.
- [`PixelDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`PixelRangeSlider(…)`

- `required PixelRangeValues values`: The start and the end of the range.
- `required ValueChanged<PixelRangeValues>? onChanged`: Called with the new values while a thumb moves; null disables it.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps; when null, any value can be chosen.
- `double minGap = 0`: The least distance between the two values.
- `ValueChanged<PixelRangeValues>? onChangeStart`: Called with the range when the user starts to change it.
- `ValueChanged<PixelRangeValues>? onChangeEnd`: Called with the range when the user is done.
- `String? startLabel`: The name of the first thumb for a screen reader; in the app's language when null.
- `String? endLabel`: The name of the second thumb for a screen reader; in the app's language when null.
- `String Function(double)? semanticFormatterCallback`: Writes a value for a screen reader, such as with a unit.

Has to be true: `min < max`.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});

  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const PixelRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          semanticFormatterCallback: (v) => '\$${v.round()}',
          onChanged: (next) => setState(() => prices = next),
        ),
        const PixelGapY(6),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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

  var prices = const PixelRangeValues(20, 60);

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
    final t = PixelTheme.of(context);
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
                            ? t.colors.fill.face
                            : t.colors.textFaint,
                      ),
                    ),
                ],
              ),
            ),
          ),
          PixelRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            onChanged: (next) => setState(() => prices = next),
            semanticFormatterCallback: (price) => '\$${price.round()}',
          ),
          const PixelGapY(6),
          PixelText(
            '$found rooms, '
            '\$${prices.start.round()} to \$${prices.end.round()}',
          ),
        ],
      ),
    );
  }
}
```
