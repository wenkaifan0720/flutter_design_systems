# Tour in Pixel

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/pixel_art.md) for a hint that is always there.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/pixel_art.md) for a note about one thing.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Take a quick tour

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
  Widget build(BuildContext context) {
    final gap = PixelGrid.of(context).art(6);
    return PixelTour(
      steps: [
        PixelTourStep(
          target: _search,
          title: const Text('Search'),
          body: const Text('Find any task by its words.'),
        ),
        PixelTourStep(
          target: _add,
          title: const Text('New task'),
          body: const Text('Add a task to the list.'),
        ),
        const PixelTourStep(
          title: Text('All set'),
          body: Text('Take the tour again from Help.'),
        ),
      ],
      step: _step,
      onStepChanged: (step) => setState(() => _step = step),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          PixelButton(
            key: _search,
            onPressed: () {},
            child: const Text('Search'),
          ),
          PixelButton(
            key: _add,
            onPressed: () {},
            child: const Text('New task'),
          ),
          PixelButton.primary(
            onPressed: () => setState(() => _step = 0),
            child: const Text('Take the tour'),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const PixelApp(
    home: Center(child: TakeTour()),
  ),
);
```

## Parameters

- `steps`: The steps, `PixelTourStep`s in order: each a `target` (a GlobalKey on the part it points at), a `title`, a `body` and a `side`. The last has no target: its card stands in the middle of the screen.
- `step`: The step showing, or null while the tour is off.
- `onStepChanged`: Called with the next step, or null when the tour ends.
- `onFinish, onSkip`: Called when Done finishes the tour, or Skip or Escape ends it.
- `style`: Overrides for the card, over the theme's `tourStyle`.

API: [PixelTour](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelTour-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus moves into the card, on Next; Tab stays inside the card until the tour ends, then focus returns to where it was. Escape skips the tour.
- **Screen readers.** Each step is announced with its title and its place, such as "Search, Step 1 of 3"; the screen behind the card is hidden until the tour ends.
- **Direction and type.** In right-to-left text the card mirrors its place beside the target. At 200% text the card grows and stays inside the screen, flipping to the other side of a target when there is no room.
