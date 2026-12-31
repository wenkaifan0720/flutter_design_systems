# Range slider: `RetroDesktopRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`RetroDesktopSlider`](slider.md) for a single value.
- [`RetroDesktopDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`RetroDesktopRangeSlider(…)`

- `required RawRangeValues values`: The two values.
- `required ValueChanged<RawRangeValues>? onChanged`: Called with the new values; null disables it.
- `double min = 0`: The least value.
- `double max = 1`: The greatest value.
- `int? divisions`: Into how many steps it is divided; null for none.
- `Widget? label`: The label above it.
- `String Function(double)? valueLabel`: Writes a value for a screen reader; null writes the number.
- `String? startLabel`: The name of the first thumb for a screen reader; null takes one in the app's language.
- `String? endLabel`: The name of the second thumb for a screen reader; null takes one in the app's language.

Has to be true: `divisions == null || divisions > 0`.

## Its pieces

`RawRangeValues(start, end)`: The two ends of a range.

- `double start`: The smaller value.
- `double end`: The larger value.

Has to be true: `start <= end`.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopRangeSlider(
            values: prices,
            max: 100,
            divisions: 20,
            label: Text('Price'),
            onChanged: (next) => setState(() => prices = next),
            valueLabel: (price) => '\$${price.round()}',
          ),
          const SizedBox(height: 12),
          Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
        ],
      ),
    ),
  );
}
```

## Show bars above the track

The bars show how many rooms there are at each price. Move either end: the bars outside the range turn quiet and the number of rooms changes. The bars are plain boxes above the slider.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    final t = RetroDesktopTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: RetroDesktopSurface(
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
                              ? t.colors.highlight
                              : t.colors.platinumDark,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            RetroDesktopRangeSlider(
              values: prices,
              max: 100,
              divisions: 20,
              label: Text('Price'),
              valueLabel: (price) => '\$${price.round()}',
              onChanged: (next) => setState(() => prices = next),
            ),
            const SizedBox(height: 12),
            Text(
              '$found rooms, '
              '\$${prices.start.round()} to \$${prices.end.round()}',
            ),
          ],
        ),
      ),
    );
  }
}
```
