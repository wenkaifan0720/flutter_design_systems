# Tour: `ExpressiveTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`ExpressiveTooltip`](tooltip.md) for a hint that is always there.
- [`ExpressivePopover`](popover.md) for a note about one thing.

## How it is made

`ExpressiveTour(…)`

- `required List<ExpressiveTourStep> steps`: The steps, in order.
- `required int? step`: The current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the step to show, or with null when the tour ends.
- `VoidCallback? onFinish`: Called when the tour ends with "Done" on the last step.
- `VoidCallback? onSkip`: Called when the tour ends with "Skip" or Escape.
- `double width = 320`: The largest width of a step.
- `required Widget child`: The page.

## Its pieces

`ExpressiveTourStep(…)`: One step of an `ExpressiveTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it points at; null shows the card in the middle of the screen.
- `required String title`: The title.
- `Widget? description`: A text or any other widget below the title.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target on which the card is, when there is room.
- `bool targetInteractive = false`: Whether the target can be used during the step.

Used with it: [`ExpressiveFilledButton`](button.md), [`ExpressiveOutlinedButton`](buttons.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
  Widget build(BuildContext context) => ExpressiveTour(
    steps: [
      ExpressiveTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      ExpressiveTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const ExpressiveTourStep(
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
        ExpressiveOutlinedButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        ExpressiveOutlinedButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        ExpressiveFilledButton(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
