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

## Parameters

- `values`: The range's two ends.
- `onChanged`: Called with the new range as a thumb moves; null turns it off.
- `min`: The least value.
- `max`: The most.
- `divisions`: How many steps; smooth when null.
- `minGap`: How near the two ends may come.
- `onChangeStart`: Called as a drag starts.
- `onChangeEnd`: Called as it ends.
- `valueText`: How a screen reader says each end; by default a whole percentage of the range.
- `startLabel`: The lower thumb's name to a screen reader; null: the text's own.
- `endLabel`: The upper thumb's name to a screen reader.

API: [LacquerRangeSlider](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
