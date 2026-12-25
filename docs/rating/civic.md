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

- `value`: The rating; 0 is none yet.
- `onChanged`: Receives the rating chosen.
- `itemCount`: How many steps there are.
- `labels`: Says each step as text, from the lowest.
- `labelText`: Asks the question.
- `readOnly`: Shows a rating that cannot be changed.

API: [CivicRating](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicRating-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the rating. Use the arrow keys on a slider, or activate one of the individual stars. The score stays visible after focus leaves.
- **Screen readers.** Inspect the name and current score, then move past the marks to the numeric result.
- **Direction and type.** Switch to RTL to inspect the order of the marks. The score below them follows the text scale.
