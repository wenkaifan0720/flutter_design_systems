# Rating: `NeumorphicRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`NeumorphicRadioGroup`](radio-group.md) for answers that have names.
- [`NeumorphicSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`NeumorphicRating(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required double value`: The number of filled stars, from 0 to `count`.
- `int count = 5`: How many stars there are.
- `ValueChanged<int>? onChanged`: Called with the new rating; null only shows it.
- `bool enabled = true`: Whether it can be changed, with `onChanged`.
- `double size = 24`: The width and height of a star, unless the style sets a size.

Has to be true: `count > 0`; `value >= 0 && value <= count`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicRating(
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
