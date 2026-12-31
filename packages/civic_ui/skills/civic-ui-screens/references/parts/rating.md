# Rating: `CivicRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`CivicRadioGroup`](radio-group.md) for answers that have names.
- [`CivicSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`CivicRating(…)`

- `required double value`: The score, from 0 for none to `itemCount`.
- `required ValueChanged<double>? onChanged`: Called with the new score; null disables it.
- `int itemCount = 5`: The highest score.
- `bool allowHalf = false`: Whether half scores can be given.
- `bool readOnly = false`: Whether it only shows `value`.
- `List<String>? labels`: A word for each score, from 1 up, shown after the number; one for every score.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `String Function(double)? valueLabel`: Writes the score, also for a screen reader; when null, such as "4 of 5: Easy".
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `itemCount > 0`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:civic_ui/civic_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  double score = 0;

  @override
  Widget build(BuildContext context) => CivicRating(
    labelText: 'Rate the guide',
    value: score,
    labels: const ['Very poor', 'Poor', 'Fair', 'Good', 'Very good'],
    onChanged: (next) => setState(() => score = next),
  );
}
```
