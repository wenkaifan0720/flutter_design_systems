# Range slider in Hologram

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/hologram.md) for a first and a last day.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a price range

Each knob is a Tab stop: the arrow keys step it, Page Up and Page Down move a tenth of the range, Home and End go to the ends. The knobs never cross.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ChoosePriceRange extends StatefulWidget {
  const ChoosePriceRange({super.key});

  @override
  State<ChoosePriceRange> createState() => _ChoosePriceRangeState();
}

class _ChoosePriceRangeState extends State<ChoosePriceRange> {
  var prices = const HologramRangeValues(20, 60);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramRangeSlider(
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
  const HologramApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Parameters

- `values`: Where the knobs are, a `HologramRangeValues`.
- `onChanged`: Called as a knob moves; null turns it off.
- `min`: The least value.
- `max`: The most value.
- `divisions`: How many steps; null for any value.
- `minGap`: The least distance between the knobs.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.
- `startLabel`: What a screen reader calls the lower knob.
- `endLabel`: What a screen reader calls the upper knob.
- `semanticFormatterCallback`: A value's words for a screen reader.
- `style`: Overrides, over `HologramThemeData.rangeSliderStyle`, for each state: the light (`sideColor`).

API: [HologramRangeSlider](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
