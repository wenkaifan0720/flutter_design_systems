# Rating in Retro Desktop

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/retro_desktop.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/retro_desktop.md) for a value anywhere between two ends.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Rate a guide

Read the score out of five below the stars.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class RateGuide extends StatefulWidget {
  const RateGuide({super.key});
  @override
  State<RateGuide> createState() => _RateGuideState();
}

class _RateGuideState extends State<RateGuide> {
  int score = 3;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopRating(
          semanticLabel: 'Rate the guide',
          value: score.toDouble(),
          onChanged: (next) => setState(() => score = next),
        ),
        const SizedBox(height: 12),
        Text('Rated $score out of 5'),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: RateGuide()),
  ),
);
```

## Parameters

- `value`: Score currently shown by the marks.
- `semanticLabel`: Names what the reader is rating.
- `onChanged`: Receives the new score.

API: [RetroDesktopRating](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopRating-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the rating. Use the arrow keys on a slider, or activate one of the individual stars. The score stays visible after focus leaves.
- **Screen readers.** Inspect the name and current score, then move past the marks to the numeric result.
- **Direction and type.** Switch to RTL to inspect the order of the marks. The score below them follows the text scale.
