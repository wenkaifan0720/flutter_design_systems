# Rating in Liquid Glass

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/liquid_glass.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) for a value anywhere between two ends.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Rate a guide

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

void main() => runApp(
  const GlassApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: How many stars are filled, from 0 to `count`; any fraction shows.
- `onChanged`: Called with each value set, a drag's as it goes.
- `count`: How many stars.
- `allowHalf`: Whether a value can end in a half star.
- `readOnly`: Whether it only shows `value`: no input and no tab stop, and a screen reader hears a value, not something that can't be used.
- `labels`: What each value is called, from one star up, shown under the stars; none when null.
- `size`: How large a star is, 24 when null and 16 with a Mac's sizes (`GlassDevice`).
- `color`: The colour of the stars chosen; the page's accent (`GlassScope.accentOf`) when null.
- `semanticLabel`: What a screen reader calls it; "Rating" when null.

API: [GlassRating](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassRating-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it is one Tab stop: the arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many. In the others each mark is a stop.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
