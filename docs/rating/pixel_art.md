# Rating in Pixel

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/pixel_art.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/pixel_art.md) for a value anywhere between two ends.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Rate a guide

Read the score out of five below the stars.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});

  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  int score = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelRating(
        semanticLabel: 'Rate the guide',
        value: score.toDouble(),
        onChanged: (next) => setState(() => score = next.round()),
      ),
      const PixelGapY(6),
      Text('Rated $score out of 5'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The number of filled stars.
- `semanticLabel`: The name for a screen reader.
- `onChanged`: Called with the new value; null disables it.
- `count`: The number of all stars.
- `allowHalf`: Whether half stars can be given.

API: [PixelRating](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelRating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
