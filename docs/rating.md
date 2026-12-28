# Rating

A rating gives a mark on a short scale, such as one to five stars.

**Use it** for what people think of something, such as a guide or a stay.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group.md) for answers that have names.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) for a value anywhere between two ends.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/cupertino.md).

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
