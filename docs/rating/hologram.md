# Rating in Hologram

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hologram.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md) for a value anywhere between two ends.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Rate a guide

The arrow keys add or take away a star (mirrored right to left), Home and End set none or all, and a figure key sets that many.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramRating(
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
  const HologramApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: How many stars are lit: 0 to `count`.
- `onChanged`: Called with the new value; null turns it off.
- `count`: How many stars.
- `allowHalf`: Whether a star's first half sets a half.
- `readOnly`: Whether it only shows a value.
- `size`: A star's box; a target is never smaller than 40 square.
- `semanticLabel`: What a screen reader calls it.
- `focusNode`: Its focus node.
- `autofocus`: Whether it takes focus when it first appears.
- `style`: Overrides, over `HologramThemeData.ratingStyle`, for each state: the lit stars' light (`sideColor`) and the unlit stars' outline (`iconColor`).

API: [HologramRating](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramRating-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the rating. Use the arrow keys on a slider, or activate one of the individual stars. The score stays visible after focus leaves.
- **Screen readers.** Inspect the name and current score, then move past the marks to the numeric result.
- **Direction and type.** Switch to RTL to inspect the order of the marks. The score below them follows the text scale.
