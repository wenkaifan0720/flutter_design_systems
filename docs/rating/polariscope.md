# Rating in Polariscope

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/polariscope.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/polariscope.md) for a value anywhere between two ends.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Rate a guide

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeRating(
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
  const PolariscopeApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The number of filled stars.
- `onChanged`: Called with the new rating; null disables it.
- `count`: The number of stars.
- `allowHalf`: Whether half stars can be given.
- `readOnly`: Whether it only shows `value`.
- `size`: The width of a star.
- `semanticLabel`: The name for a screen reader.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [PolariscopeRating](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeRating-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it is one Tab stop: the arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many. In the others each mark is a stop.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
