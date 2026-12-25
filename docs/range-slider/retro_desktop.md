# Range slider in Retro Desktop

A range slider sets a lowest and a highest value on one track.

**Use it** for a filter with two ends, such as a price range.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/retro_desktop.md) for a single value.
- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker/retro_desktop.md) for a first and a last day.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a price range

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ChoosePriceRange()),
  ),
);
```

## Parameters

- `values`: Lower and upper prices on the track.
- `max`: Largest allowed price.
- `valueLabel`: Formats the selected price in dollars.
- `label`: Names the price range.
- `onChanged`: Receives the updated bounds.

API: [RetroDesktopRangeSlider](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopRangeSlider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two ends and use the arrows to adjust the focused value.
- **Screen readers.** Inspect each adjustable end separately. The price summary gives both values together.
- **Direction and type.** Switch direction to compare the two ends of the track. Try larger text while the bounds are close together.
