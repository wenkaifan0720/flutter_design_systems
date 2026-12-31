# Rating: `SpectrumRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`SpectrumRadioGroup`](radio-group.md) for answers that have names.
- [`SpectrumSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`SpectrumRating(…)`

- `required double value`: The number of filled stars.
- `required ValueChanged<double>? onChanged`: Called with the new value; null disables it.
- `int count = 5`: The number of stars.
- `bool allowHalf = false`: Whether half stars can be chosen.
- `bool readOnly = false`: Whether it only shows `value`.
- `double size = 24`: The width of a star.
- `String? semanticLabel`: The name for a screen reader; "Rating" in the app's language when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `value >= 0 && value <= count`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumRating(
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
