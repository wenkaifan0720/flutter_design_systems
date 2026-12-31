# Rating: `AntRate`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`AntRadioGroup`](radio-group.md) for answers that have names.
- [`AntSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`AntRate(…)`

- `required double value`: The number of filled stars.
- `required ValueChanged<double>? onChanged`: Called with the new number of stars; when null, it only shows the `value`.
- `int count = 5`: The number of stars.
- `bool allowHalf = false`: Whether half stars can be chosen.
- `AntSize size = AntSize.middle`: The size of a star on a desktop.
- `AntIconData? icon`: The icon, instead of a star, such as a heart.
- `String? semanticLabel`: The name for a screen reader; "Rating" in the app's language when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `value >= 0 && value <= count`.

## Its pieces

`AntIconData(path, …)`: The shape of an icon, in one colour.

- `String path`: The SVG path data.
- `Rect box = innerBox`: The part of the drawing that fills the icon's square.
- `bool evenOdd = false`: Whether a shape inside another cuts a hole in it whichever way it runs.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`AntSize`: `small`, `middle`, `large`

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntRate(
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
