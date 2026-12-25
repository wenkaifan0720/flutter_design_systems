# Rating: `FrostedRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`FrostedRadioGroup`](radio-group.md) for answers that have names.
- [`FrostedSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`FrostedRating(…)`

- `required double value`: Score currently shown by the marks.
- `required String semanticLabel`: Names what the reader is rating.
- `ValueChanged<double>? onChanged`: Receives the new score.
- `int max = 5`: How many stars.
- `bool allowHalf = false`: Whether a score may end in half a star.
- `double size = 28`: A star's size.
- `FocusNode? focusNode`
- `bool autofocus = false`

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
