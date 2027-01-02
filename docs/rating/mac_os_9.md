# Rating in Mac OS 9

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/mac_os_9.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/mac_os_9.md) for a value anywhere between two ends.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Rate a guide

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Rating(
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
  const MacOs9App(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: How many stars are given.
- `onChanged`: Called with the new rating.
- `count`: How many stars there are.
- `allowHalf`: Whether half a star can be given.
- `readOnly`: Whether the stars only show a rating.
- `semanticLabel`: What is rated, for screen readers.

API: [MacOs9Rating](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Rating-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems it is one Tab stop: the arrow keys change it by a step, Home clears it, End gives the most, and a digit gives that many. In the others each mark is a stop.
- **Screen readers.** It is read with its value, such as "Rating, 3 of 5". One that only shows a rating is read as text.
- **Direction and type.** The marks run from the reading start.
