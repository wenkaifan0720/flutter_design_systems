# Rating in HyperOS

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hyper.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hyper.md) for a value anywhere between two ends.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Rate a guide

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperRating(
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
  const HyperApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The current rating.
- `onChanged`: Called with the new rating. Null disables it.
- `count`: The number of stars.
- `allowHalf`: Whether half stars can be chosen.
- `readOnly`: Whether the rating can only be read.
- `size`: The size of a star.
- `semanticLabel`: The name of the rating, for a screen reader.
- `focusNode`: The focus node of the rating.
- `autofocus`: Whether it takes the focus when it appears.
- `style`: The feel for this rating: `accent` colours the stars up to the value.

API: [HyperRating](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperRating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
