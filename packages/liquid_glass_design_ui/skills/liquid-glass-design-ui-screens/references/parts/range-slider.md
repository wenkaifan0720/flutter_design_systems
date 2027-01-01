# Range slider: `GlassRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`GlassSlider`](slider.md) for a single value.
- [`GlassCalendar.range`](date-range-picker.md) for a first and a last day.

## How it is made

`GlassRangeSlider(…)`

- `required RawRangeValues values`: Where the two knobs are, from `min` to `max`.
- `required ValueChanged<RawRangeValues>? onChanged`: Called while a knob is pulled, and once more with where it will rest; also for keys and screen readers.
- `ValueChanged<RawRangeValues>? onChangeStart`: Called with the values when a knob is touched, and when it is let go.
- `ValueChanged<RawRangeValues>? onChangeEnd`: Called with the values when a knob is touched, and when it is let go.
- `double min = 0`: The values at the two ends.
- `double max = 1`: The values at the two ends.
- `double minGap = 0`: How close the two values may come.
- `double? step`: How far the values a knob can rest on are apart, and how far an arrow key or a screen reader goes at once, as `GlassSlider.step`.
- `List<GlassSliderTick>? ticks`: Marks under the line, as `GlassSlider.ticks`; none when null.
- `Color? color`: The colour of the line between the knobs; the page's accent when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? startLabel`: What a screen reader calls the lower knob.
- `String? endLabel`: What a screen reader calls the upper knob.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value; as a share of the way in percent when null.
- `String Function(RawRangeValues)? spanLabel`: Words above the span while a knob is pulled, such as "3 nights"; none when null.

Has to be true: `min < max`; `minGap >= 0`; `step == null || step > 0`.

## Its pieces

`GlassDevice`: `mobile`, `desktop`

`GlassScope(…)`: Holds the page that the glass inside it looks through: put one around each screen's content.

- `bool? reduceTransparency`: Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
- `GlassAccent? accent`: The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is.
- `double? tintAmount`: How tinted the glass on it is, from -1 to 1, as Apple's Tint Amount in Settings > Appearance > Liquid Glass: -1 is its clear end, where glass lets more of the page through and frosts it less, 0 its default, and 1 its tinted end, where glass is more opaque and frosted more, so that what is on it stands out more.
- `Widget? child`: What is on it.

Has to be true: `tintAmount == null || (tintAmount >= -1 && tintAmount <= 1)`.

`GlassSliderTick(value, …)`: A mark under the line of a `GlassSlider` or a `GlassRangeSlider`, at one of its values.

- `double value`: Where it is, from the slider's min to its max.
- `String? label`: Its name: what a screen reader says at `value`.

`RawRangeValues(start, end)`: The two ends of a range.

- `double start`: The smaller value.
- `double end`: The larger value.

Has to be true: `start <= end`.

## Choose a price range

Move each end of the price filter. The lowest and the highest price are written out in dollars.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassRangeSlider(
          values: prices,
          max: 100,
          step: 5,
          minGap: 5,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          semanticFormatterCallback: (price) => '\$${price.round()}',
          onChanged: (next) => setState(() => prices = next),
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
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    final accent = GlassScope.accentOf(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            // Half a thumb: each bar stands above its own prices.
            padding: EdgeInsets.symmetric(
              horizontal: GlassDevice.of(context) == GlassDevice.desktop
                  ? 10
                  : 19,
            ),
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
                            ? accent
                            : accent.withValues(alpha: .2),
                      ),
                    ),
                ],
              ),
            ),
          ),
          GlassRangeSlider(
            values: prices,
            max: 100,
            step: 5,
            startLabel: 'Minimum price',
            endLabel: 'Maximum price',
            semanticFormatterCallback: (price) => '\$${price.round()}',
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
```
