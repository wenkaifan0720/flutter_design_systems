# Rating in Ant Design

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/ant.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/ant.md) for a value anywhere between two ends.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Rate a guide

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

void main() => runApp(
  const AntApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The number of filled stars.
- `onChanged`: Called with the new number of stars; when null, it only shows the `value`.
- `count`: The number of stars.
- `allowHalf`: Whether half stars can be chosen.
- `size`: The size of a star on a desktop.
- `icon`: The icon, instead of a star, such as a heart.
- `semanticLabel`: The name for a screen reader; "Rating" in the app's language when null.

API: [AntRate](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRate-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it is one Tab stop: the arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many. In the others each mark is a stop.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
