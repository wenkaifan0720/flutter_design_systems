# Rating: `RetroDesktopRating`

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [`RetroDesktopRadioGroup`](radio-group.md) for answers that have names.
- [`RetroDesktopSlider`](slider.md) for a value anywhere between two ends.

## How it is made

`RetroDesktopRating(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required double value`: How many stars are filled; a part of one is possible in a rating to read.
- `int max = 5`: How many stars there are.
- `ValueChanged<int>? onChanged`: Called with the chosen number of stars; null makes it a rating to read.
- `bool enabled = true`: Whether it can be changed; if false it is dimmed.

Has to be true: `max > 0`; `value >= 0 && value <= max`.

Used with it: [`RetroDesktopSurface`](page.md).

## Rate a guide

Choose a rating for the guide and read the score out of five.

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
```
