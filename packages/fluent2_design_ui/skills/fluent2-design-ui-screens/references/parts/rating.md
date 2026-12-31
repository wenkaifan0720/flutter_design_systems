# Rating: `Fluent2Rating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`Fluent2RadioGroup`](radio-group.md) for answers that have names.
- [`Fluent2Slider`](slider.md) for a value anywhere between two ends.

## How it is made

`Fluent2Rating(…)`

- `required double value`: The rating, from 0 for none to `max`.
- `required ValueChanged<double>? onChanged`: Called with the new rating; null disables it.
- `required String semanticLabel`: The name for a screen reader.
- `int max = 5`: The number of stars.
- `bool allowHalf = false`: Whether half stars can be given.
- `Fluent2RatingColor color = Fluent2RatingColor.neutral`: The colour of the stars.
- `Fluent2RatingSize size = Fluent2RatingSize.extraLarge`: The size of the stars.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `max > 0`; `value >= 0 && value <= max`.

## Its pieces

`Fluent2RatingColor`: `neutral`, `brand`, `marigold`

`Fluent2RatingSize`: `small`, `medium`, `large`, `extraLarge`

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Rating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('Rated ${score.round()} out of 5'),
    ],
  );
}
```
