# Range slider in One UI

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/one_ui.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/one_ui.md) for a first and a last day.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Choose a price range

```dart
import 'package:one_design_ui/one_design_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});

  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const OneRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OneRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          semanticFormatterCallback: (v) => '\$${v.round()}',
          onChanged: (next) => setState(() => prices = next),
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Parameters

- `values`: The current start and end.
- `onChanged`: Called with the new range as a knob moves. Null disables the slider.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: The number of steps. Null allows any value.
- `minGap`: The smallest distance between the two knobs.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.
- `startLabel`: The name of the first knob, for a screen reader.
- `endLabel`: The name of the second knob, for a screen reader.
- `semanticFormatterCallback`: How a screen reader reads a value.

API: [OneRangeSlider](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
