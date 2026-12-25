# Range slider in Civic

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/civic.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/civic.md) for a first and a last day.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a price range

Tab reaches each end in turn; the arrow keys move it a step.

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

void main() => runApp(
  const CivicApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Parameters

- `values`: The range, from its start to its end.
- `onChanged`: Receives the range as either end moves.
- `min`: The track’s start.
- `max`: The track’s end.
- `divisions`: How many steps the track has.
- `labelText`: Asks for the range.
- `valueLabel`: Says a value as text, at each end and to a screen reader.

API: [CivicRangeSlider](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
