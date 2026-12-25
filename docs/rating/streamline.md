# Rating in Streamline

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/streamline.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/streamline.md) for a value anywhere between two ends.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Rate a guide

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineRating(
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
  const StreamlineApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: The rating: how many jewel lamps are lit.
- `onChanged`: Called with each new rating; null disables it.
- `count`: How many lamps.
- `allowHalf`: Whether half a lamp can be chosen.
- `readOnly`: Whether it only shows the rating.
- `size`: A lamp's size.
- `semanticLabel`: What a screen reader calls it.
- `focusNode`: Its focus.
- `autofocus`: Whether it takes focus when it appears.

API: [StreamlineRating](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineRating-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the rating. Use the arrow keys on a slider, or activate one of the individual stars. The score stays visible after focus leaves.
- **Screen readers.** Inspect the name and current score, then move past the marks to the numeric result.
- **Direction and type.** Switch to RTL to inspect the order of the marks. The score below them follows the text scale.
