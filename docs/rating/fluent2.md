# Rating in Fluent

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/fluent2.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/fluent2.md) for a value anywhere between two ends.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Rate a guide

Read the score out of five below the stars.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Rating(
        semanticLabel: 'Rate the guide',
        value: score,
        onChanged: (next) => setState(() => score = next),
      ),
      const SizedBox(height: 12),
      Text('Rated ${score.round()} out of 5'),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The rating, from 0 for none to `max`.
- `semanticLabel`: The name for a screen reader.
- `onChanged`: Called with the new rating; null disables it.

API: [Fluent2Rating](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Rating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
