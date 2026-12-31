# Rating in Art Deco

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/lacquer.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/lacquer.md) for a value anywhere between two ends.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Rate a guide

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerRating(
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
  const LacquerApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The number of filled stars.
- `onChanged`: Called with the new rating; null disables it.
- `itemCount`: The number of stars.
- `allowHalf`: Whether half stars can be chosen.
- `readOnly`: Whether it only shows `value`.
- `size`: The size of a star.
- `semanticLabel`: The name for a screen reader; "Rating" in the app's language when null.
- `focusNode`: The focus node; null creates one.

API: [LacquerRating](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerRating-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it is one Tab stop: the arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many. In the others each mark is a stop.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
