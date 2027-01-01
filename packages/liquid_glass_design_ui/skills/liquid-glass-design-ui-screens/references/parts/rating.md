# Rating: `GlassRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`GlassRadioGroup`](radio-group.md) for answers that have names.
- [`GlassSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`GlassRating(…)`

- `required double value`: How many stars are filled, from 0 to `count`; any fraction shows.
- `required ValueChanged<double>? onChanged`: Called with each value set, a drag's as it goes.
- `int count = 5`: How many stars.
- `bool allowHalf = false`: Whether a value can end in a half star.
- `bool readOnly = false`: Whether it only shows `value`: no input and no tab stop, and a screen reader hears a value, not something that can't be used.
- `List<String>? labels`: What each value is called, from one star up, shown under the stars; none when null.
- `double? size`: How large a star is, 24 when null and 16 with a Mac's sizes (`GlassDevice`).
- `Color? color`: The colour of the stars chosen; the page's accent (`GlassScope.accentOf`) when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `ValueChanged<double>? onChangeStart`: Called with the value as a change begins: a press, a drag, a key.
- `ValueChanged<double>? onChangeEnd`: Called with the value as a change ends.
- `String? semanticLabel`: What a screen reader calls it; "Rating" when null.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value; "3 of 5" when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `count > 0`; `value >= 0 && value <= count`; `labels == null || labels.length == count`.

## Rate a guide

Choose a rating for the guide and read the score out of five.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassRating(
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
