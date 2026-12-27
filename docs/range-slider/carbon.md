# Range slider in IBM Carbon

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/carbon.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/carbon.md) for a first and a last day.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a price range

```dart
import 'package:carbon_ui/carbon_ui.dart';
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
        CarbonRangeSlider(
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
  const CarbonApp(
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
- `labelText`: Its label over it, in label-01 (the screen reader's name for both thumbs and inputs unless `startLabel` and `endLabel` name them).
- `showRange`: Whether `min` and `max` show as text either side of the track (through `valueText`) where there is room, as Carbon's.
- `showInput`: Whether a number input shows at each end, the lower value's before the track and the upper's after it, where there is room, as Carbon's.
- `startLabel`: The lower thumb's name for a screen reader.
- `endLabel`: The upper thumb's name.
- `valueText`: A value as text, for a screen reader.
- `onChangeStart`: Called as a drag starts.
- `onChangeEnd`: Called as it ends.
- `style`: Overrides, over `CarbonThemeData.sliderStyle`: `RawStyle.backgroundColor` the colour of the stretch and the thumbs, `RawStyle.sideColor` the line, and the pointer over the slider (`RawStyle.mouseCursor`, resolved per state by ui_core's `RawRangeSlider`: the click cursor over the track, a grab over a thumb, grabbing for a whole drag, the arrow when off, of its own).

API: [CarbonRangeSlider](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
