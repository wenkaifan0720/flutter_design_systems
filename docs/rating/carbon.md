# Rating in IBM Carbon

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/carbon.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/carbon.md) for a value anywhere between two ends.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Rate a guide

```dart
import 'package:carbon_ui/carbon_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  double score = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CarbonRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('${score.round()} of 5'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The rating, 0 to `itemCount`.
- `onChanged`: Called with the new rating; null shows it read-only.
- `itemCount`: How many stars.
- `allowHalf`: Whether it takes halves.
- `size`: A star's side; null: the style's `RawStyle.iconSize`, else 24.
- `semanticLabel`: What a screen reader calls it.
- `style`: Overrides, over `CarbonThemeData.ratingStyle`, for each star's state (selected while it is filled, hovered, focused, disabled): the colour it fills with (`RawStyle.iconColor`; a preview in a lighter one), its side (`RawStyle.iconSize`, 24 of its own; `RawStyle.fixedSize`, at least `RawStyle.minimumSize`, at most `RawStyle.maximumSize`) and its rule (`RawStyle.side`, else `RawStyle.sideColor`).

API: [CarbonRating](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonRating-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the rating. Use the arrow keys on a slider, or activate one of the individual stars. The score stays visible after focus leaves.
- **Screen readers.** Inspect the name and current score, then move past the marks to the numeric result.
- **Direction and type.** Switch to RTL to inspect the order of the marks. The score below them follows the text scale.
