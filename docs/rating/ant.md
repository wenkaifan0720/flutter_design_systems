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

- `value`: How many stars are filled; a part of one shows too, as in an average.
- `onChanged`: Called with the new number; null: it only shows `value`.
- `count`: How many stars there are.
- `allowHalf`: Whether half a star can be given.
- `size`: How large a star is.
- `icon`: What stands in a star's place, such as a heart.
- `semanticLabel`: Its name for a screen reader; "Rating" in the reader's language when null.

API: [AntRate](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRate-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the rating. Use the arrow keys on a slider, or activate one of the individual stars. The score stays visible after focus leaves.
- **Screen readers.** Inspect the name and current score, then move past the marks to the numeric result.
- **Direction and type.** Switch to RTL to inspect the order of the marks. The score below them follows the text scale.
