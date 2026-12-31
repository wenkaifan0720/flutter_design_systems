# Rating: `LacquerRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`LacquerRadioGroup`](radio-group.md) for answers that have names.
- [`LacquerSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`LacquerRating(…)`

- `required double value`: The number of filled stars.
- `ValueChanged<double>? onChanged`: Called with the new rating; null disables it.
- `int itemCount = 5`: The number of stars.
- `bool allowHalf = false`: Whether half stars can be chosen.
- `bool readOnly = false`: Whether it only shows `value`.
- `double size = 24`: The size of a star.
- `String? semanticLabel`: The name for a screen reader; "Rating" in the app's language when null.
- `FocusNode? focusNode`: The focus node; null creates one.

Has to be true: `itemCount > 0`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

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
```
