# Rating: `Win95Rating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`Win95RadioGroup`](radio-group.md) for answers that have names.
- [`Win95Slider`](slider.md) for a value anywhere between two ends.

## How it is made

`Win95Rating(…)`

- `required double value`: How many stars are given.
- `required ValueChanged<double>? onChanged`: Called with the new rating.
- `int count = 5`: How many stars there are.
- `bool allowHalf = false`: Whether half a star can be given.
- `bool readOnly = false`: Whether the stars only show a rating.
- `String? semanticLabel`: What is rated, for screen readers.
- `FocusNode? focusNode`: The focus node of the stars.
- `bool autofocus = false`: Whether the stars take the focus when they appear.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Rating(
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
