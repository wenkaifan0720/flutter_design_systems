# Rating in Art Deco

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/lacquer.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/lacquer.md) for a value anywhere between two ends.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Rate a guide

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerRating(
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
  const LacquerApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: How many stars are given.
- `onChanged`: Called with a new rating; null turns it off.
- `itemCount`: How many stars there are.
- `allowHalf`: Whether half a star can be given.
- `readOnly`: Whether it only shows a rating.
- `size`: A star's size; each sits in a finger-sized square.
- `semanticLabel`: Its name to a screen reader; null: "Rating".
- `focusNode`: Supplies a focus node owned and disposed by the caller.

API: [LacquerRating](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerRating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
