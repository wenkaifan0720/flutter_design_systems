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

- `steps`: The steps, in order.
- `step`: The index of the current step; null when the tour isn't running.
- `onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `onFinish`: Called when the user finishes the last step.
- `onSkip`: Called when the user skips the rest or presses Escape.
- `style`: The style of the card, over `PixelThemeData.tourStyle`, as `PixelPopoverWindow.style`.

API: [PixelTour](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelTour-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the card, to Next, and Tab stays inside. Escape ends the tour, and the focus goes back to where it was.
- **Screen readers.** Each step is read with its title and its place, such as "Search, Step 1 of 3". What is behind the card isn’t read until the tour ends.
- **Direction and type.** The card takes the side of its target that has room, and grows with larger text.
