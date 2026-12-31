# Rating in Cyberpunk

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cyberdeck.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/cyberdeck.md) for a value anywhere between two ends.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Rate a guide

Read the score out of five below the stars.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckRating(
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
  const CyberdeckApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The rating.
- `onChanged`: Called with the new rating; null disables it.
- `itemCount`: How many marks there are.
- `allowHalf`: Whether a half is possible.
- `readOnly`: Whether it only shows a rating.
- `semanticLabel`: The name for a screen reader; null takes `RawWidgetsLocalizations.ratingLabel`, in the app's language.

API: [CyberdeckRating](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckRating-class.html)

## Shared behaviour

- **Keyboard and focus.** It is one Tab stop in most design systems. The arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
