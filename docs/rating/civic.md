# Rating in Civic

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/civic.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/civic.md) for a value anywhere between two ends.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Rate a guide

```dart
import 'package:civic_ui/civic_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  double score = 0;

  @override
  Widget build(BuildContext context) => CivicRating(
    labelText: 'Rate the guide',
    value: score,
    labels: const ['Very poor', 'Poor', 'Fair', 'Good', 'Very good'],
    onChanged: (next) => setState(() => score = next),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The score, from 0 for none to `itemCount`.
- `onChanged`: Called with the new score; null disables it.
- `itemCount`: The highest score.
- `labels`: A word for each score, from 1 up, shown after the number; one for every score.
- `labelText`: The label.
- `readOnly`: Whether it only shows `value`.

API: [CivicRating](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicRating-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it is one Tab stop: the arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many. In the others each mark is a stop.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
