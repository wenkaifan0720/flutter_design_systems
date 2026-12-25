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

- `value`: The rating.
- `onChanged`: Called with each new rating; null disables it.
- `count`: How many stars.
- `allowHalf`: Whether a half star can be chosen.
- `readOnly`: Whether it only shows the rating.
- `size`: A star's size.
- `semanticLabel`: What a screen reader calls it.
- `focusNode`: Its focus.
- `autofocus`: Whether it takes focus when it appears.

API: [PolariscopeRating](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeRating-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the rating. Use the arrow keys on a slider, or activate one of the individual stars. The score stays visible after focus leaves.
- **Screen readers.** Inspect the name and current score, then move past the marks to the numeric result.
- **Direction and type.** Switch to RTL to inspect the order of the marks. The score below them follows the text scale.
