# Rating: `AuroraRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`AuroraRadioGroup`](radio-group.md) for answers that have names.
- [`AuroraSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`AuroraRating(…)`

- `required double value`: How many stars are filled.
- `required ValueChanged<double>? onChanged`: Called with the new rating; null disables it.
- `int count = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half a star can be chosen.
- `bool readOnly = false`: Whether it only shows the `value`.
- `double size = 24`: The width of a star.
- `String? semanticLabel`: The name for a screen reader; null is "Rating" in the app's language.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `value >= 0 && value <= count`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraRating(
        semanticLabel: 'Rate the guide',
        value: score.toDouble(),
        onChanged: (next) => setState(() => score = next.round()),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}
```
