# Rating: `ComicRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`ComicRadioGroup`](radio-group.md) for answers that have names.
- [`ComicSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`ComicRating(…)`

- `String? semanticLabel`: The name for a screen reader; "Rating" in the app's language when null.
- `required int value`: The number of filled stars; 0 for none.
- `int of = 5`: The number of all stars.
- `ValueChanged<int>? onChanged`: Called with the new rating; null only shows it.
- `double size = 28`: The width of a star.
- `bool clearable = true`: Whether a press on the chosen star removes the rating.

Has to be true: `value >= 0 && value <= of`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}
```
