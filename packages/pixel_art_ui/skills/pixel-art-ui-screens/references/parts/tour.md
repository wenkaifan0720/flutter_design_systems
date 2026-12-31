# Tour: `PixelTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`PixelTooltip`](tooltip.md) for a hint that is always there.
- [`PixelPopover`](popover.md) for a note about one thing.

## How it is made

`PixelTour(…)`

- `required List<PixelTourStep> steps`: The steps, in order.
- `required int? step`: The index of the current step; null when the tour isn't running.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the user finishes the last step.
- `VoidCallback? onSkip`: Called when the user skips the rest or presses Escape.

## Its pieces

`PixelTourStep(…)`: A step of a `PixelTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about; when null, the card is in the middle.
- `required Widget title`: The title of the card.
- `Widget? body`: The text of the card.
- `String? semanticLabel`: The name for a screen reader; the text of `title` when null.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target on which the card is, where it has space.
- `bool targetInteractive = false`: Whether the target can be used during the step.

Used with it: [`PixelButton`](button.md), [`PixelGrid`](drawn-in-pixels.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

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
```
