# Rating: `MinimalRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`MinimalRadioGroup`](radio-group.md) for answers that have names.
- [`MinimalSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`MinimalRating(…)`

- `required double value`: The rating, from 0 to `max`.
- `ValueChanged<int>? onChanged`: Called with the new rating; null only shows `value`.
- `int max = 5`: The number of stars.
- `double? size`: The size of a star; null uses the style's `iconSize`, or 20.
- `String? semanticLabel`: The name for a screen reader.
- `bool allowClear = true`: Whether the rating can go back to 0, as by pressing the current one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `max > 0`; `value >= 0 && value <= max`; `size == null || size > 0`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalRating(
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
