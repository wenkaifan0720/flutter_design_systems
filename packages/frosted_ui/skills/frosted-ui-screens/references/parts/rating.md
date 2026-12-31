# Rating: `FrostedRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`FrostedRadioGroup`](radio-group.md) for answers that have names.
- [`FrostedSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`FrostedRating(…)`

- `required double value`: The number of stars.
- `required String semanticLabel`: Its name for a screen reader.
- `ValueChanged<double>? onChanged`: Called with the new rating; null only shows it.
- `int max = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half stars are allowed.
- `double size = 28`: The size of a star.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `value >= 0 && value <= max`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('${score.round()} of 5'),
    ],
  );
}
```
