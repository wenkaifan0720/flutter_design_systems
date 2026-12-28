# Tour

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover.md) for a note about one thing.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/cupertino.md).

## Take a quick tour

The page is dimmed except for the part being explained. Next, Back, Skip and Escape move through the tour.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});
  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _add = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => AntTour(
    steps: [
      AntTourStep(
        target: _search,
        title: const Text('Search'),
        description: const Text('Find any task by its words.'),
      ),
      AntTourStep(
        target: _add,
        title: const Text('New task'),
        description: const Text('Add a task to the list.'),
      ),
      const AntTourStep(
        title: Text('All set'),
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AntButton(key: _search, onPressed: () {}, child: const Text('Search')),
        AntButton(key: _add, onPressed: () {}, child: const Text('New task')),
        AntButton(
          type: AntButtonType.primary,
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The stops, in order.
- `step`: The stop that shows; null while there is no tour.
- `onStepChanged`: Called with the stop to show next, and with null at the end.
- `onFinish`: Called after the last stop.
- `onSkip`: Called where the reader leaves before.
- `child`: The page.

API: [AntTour](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
