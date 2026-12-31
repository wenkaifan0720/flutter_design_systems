# Rating: `ExpressiveRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`ExpressiveRadioGroup`](radio-group.md) for answers that have names.
- [`ExpressiveSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`ExpressiveRating(…)`

- `required double value`: The number of stars, rounded to halves.
- `int max = 5`: The number of stars.
- `ValueChanged<int>? onChanged`: Called with the number of the star that is pressed; null only shows the rating.
- `ExpressiveRatingSize size = ExpressiveRatingSize.medium`: The size of the stars.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `max > 0`; `value >= 0 && value <= max`.

## Its pieces

`ExpressiveRatingSize`: `small`, `medium`, `large`

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveRating(
        semanticLabel: 'Rate the guide',
        value: score.toDouble(),
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}
```
