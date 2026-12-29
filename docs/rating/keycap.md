# Rating in Keycap

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/keycap.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/keycap.md) for a value anywhere between two ends.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Rate a guide

Read the score out of five below the stars.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapRating(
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
  const KeycapApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: How many stars are filled.
- `semanticLabel`: Its name, for a screen reader.
- `onChanged`: Called with the new value; null turns it off.

API: [KeycapRating](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapRating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
