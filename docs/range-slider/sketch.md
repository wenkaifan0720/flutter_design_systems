# Range slider in Sketch

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/sketch.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/sketch.md) for a first and a last day.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose a price range

```dart
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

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
        SketchRangeSlider(
          values: prices,
          max: 100,
          divisions: 20,
          startLabel: 'Minimum price',
          endLabel: 'Maximum price',
          onChanged: (next) => setState(() => prices = next),
        ),
        const SizedBox(height: 12),
        Text('From \$${prices.start.round()} to \$${prices.end.round()}'),
      ],
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Parameters

- `values`: The two values.
- `onChanged`: Called as a thumb moves; null turns it off.
- `min`: The least value.
- `max`: The most.
- `divisions`: How many steps the line has; smooth when null.
- `minGap`: The minimum space kept between the two values.
- `startLabel`: The lower thumb's name for a screen reader.
- `endLabel`: The upper thumb's name.
- `valueText`: A value as text, for a screen reader.
- `onChangeStart`: Called as a drag starts.
- `onChangeEnd`: Called as it ends.
- `style`: Overrides, over `SketchThemeData.sliderStyle`: `RawStyle.backgroundColor` the colour of the stretch and the thumbs, `RawStyle.sideColor` the line.

API: [SketchRangeSlider](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
