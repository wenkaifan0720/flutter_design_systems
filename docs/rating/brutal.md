# Rating in Brutalism

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/brutal.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/brutal.md) for a value anywhere between two ends.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Rate a guide

Read the score out of five below the stars.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalRating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('Rated $score out of 5'),
    ],
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The rating, 0 to `max`.
- `semanticLabel`: The name for a screen reader.
- `onChanged`: Called with the new rating; null disables it.

API: [BrutalRating](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalRating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
