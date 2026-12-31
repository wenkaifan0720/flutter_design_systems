# Rating in Hologram

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hologram.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md) for a value anywhere between two ends.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Rate a guide

The arrow keys add or take away a star (mirrored right to left), Home and End set none or all, and a figure key sets that many.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramRating(
        semanticLabel: 'Rate the guide',
        value: score.toDouble(),
        onChanged: (next) => setState(() => score = next.round()),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The number of stars, from 0 to `count`.
- `onChanged`: Called with the new value; null disables it.
- `count`: The most stars.
- `allowHalf`: Whether half stars can be chosen.
- `readOnly`: Whether it only shows a value.
- `size`: The size of a star.
- `semanticLabel`: The name for a screen reader.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: Its style, over `HologramThemeData.ratingStyle`.

API: [HologramRating](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramRating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
