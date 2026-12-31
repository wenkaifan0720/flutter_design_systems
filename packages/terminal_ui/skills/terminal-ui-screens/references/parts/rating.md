# Rating: `TermRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`TermRadio`](radio-group.md) for answers that have names.
- [`TermSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`TermRating(…)`

- `required int value`: The rating, from 0 to `max`.
- `required ValueChanged<int>? onChanged`: Called with the new rating; null makes it only a mark.
- `required String semanticLabel`: What is rated, as the name for a screen reader.
- `int max = 5`: The best rating.
- `bool showCount = true`: Whether the rating is also written, as in "3/5".
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `max > 0`; `value >= 0 && value <= max`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('$score of 5'),
    ],
  );
}
```
