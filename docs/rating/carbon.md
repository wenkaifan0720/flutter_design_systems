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

- `value`: The rating, from 0 to `itemCount`.
- `onChanged`: Called with the new rating; null only shows it.
- `itemCount`: How many stars there are.
- `allowHalf`: Whether half stars can be given.
- `size`: The width and height of a star; null uses the style's `iconSize`, or 24.
- `semanticLabel`: The name for a screen reader.
- `style`: The style of a star, over `CarbonThemeData.ratingStyle`.

API: [CarbonRating](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonRating-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it is one Tab stop: the arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many. In the others each mark is a stop.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
