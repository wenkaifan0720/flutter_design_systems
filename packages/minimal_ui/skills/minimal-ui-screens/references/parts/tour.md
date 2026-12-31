# Tour: `MinimalTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`MinimalTooltip`](tooltip.md) for a hint that is always there.
- [`MinimalPopover`](popover.md) for a note about one thing.

## How it is made

`MinimalTour(…)`

- `required List<MinimalTourStep> steps`: The steps.
- `required int? step`: The index of the step that shows; null for no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the step to show next, and with null at the end of the tour.
- `VoidCallback? onFinish`: Called when the reader is done with the last step.
- `VoidCallback? onSkip`: Called when the reader leaves the tour early, with its button or Escape.
- `double width = 320`: The most the width of the card can be.
- `required Widget child`: The screen.

## Its pieces

`MinimalTourStep(…)`: A step of a `MinimalTour`: the widget it points at, and what it says.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it points at; null for a card in the middle of the screen.
- `required String title`: The title.
- `Widget? description`: More text under the title.
- `Widget? media`: A picture above the text.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the widget where the card stands, when there is room.
- `bool targetInteractive = false`: Whether the widget can be pressed during the step, to try it.

Used with it: [`MinimalButton`](button.md), [`MinimalButtonVariant`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
  Widget build(BuildContext context) => MinimalTour(
    steps: [
      MinimalTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      MinimalTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const MinimalTourStep(
        title: 'All set',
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
        MinimalButton(
          key: _search,
          variant: MinimalButtonVariant.secondary,
          onPressed: () {},
          child: const Text('Search'),
        ),
        MinimalButton(
          key: _add,
          variant: MinimalButtonVariant.secondary,
          onPressed: () {},
          child: const Text('New task'),
        ),
        MinimalButton(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
