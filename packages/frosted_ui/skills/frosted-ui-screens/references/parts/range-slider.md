# Range slider: `FrostedRangeSlider`

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [`FrostedSlider`](slider.md) for a single value.
- [`FrostedDateRangePicker`](date-range-picker.md) for a first and a last day.

## How it is made

`FrostedRangeSlider(…)`

- `required RawRangeValues values`: Lower and upper prices on the track.
- `required ValueChanged<RawRangeValues>? onChanged`: Receives the updated bounds.
- `double min = 0`: The track's low end.
- `double max = 1`: Largest allowed price.
- `int? divisions`: How many steps the track has; null moves freely.
- `double minGap = 0`: The least the range may span.
- `String Function(double)? semanticFormatterCallback`: Formats the selected price in dollars.
- `ValueChanged<RawRangeValues>? onChangeStart`: Called as a drag starts.
- `ValueChanged<RawRangeValues>? onChangeEnd`: Called as a drag ends.
- `String? startLabel`: Names the lower price.
- `String? endLabel`: Names the upper price.

## Choose a price range

Adjust each end of the price filter. The readout gives the lowest and highest prices in dollars.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedRangeSlider(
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
```
