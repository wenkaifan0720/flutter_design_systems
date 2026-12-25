# Range slider in Polariscope

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/polariscope.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/polariscope.md) for a first and a last day.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a price range

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});

  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const PolariscopeRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PolariscopeRangeSlider(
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
  const PolariscopeApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Parameters

- `values`: The range.
- `onChanged`: Called with each new range; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `divisions`: How many steps the range snaps to; null for none.
- `minGap`: The least room between the pins.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.
- `startLabel`: What a screen reader calls the start pin.
- `endLabel`: What a screen reader calls the end pin.
- `semanticFormatterCallback`: How a screen reader says a value.

API: [PolariscopeRangeSlider](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
