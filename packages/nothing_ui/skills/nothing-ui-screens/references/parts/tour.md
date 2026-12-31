# Tour: `NothingTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`NothingTooltip`](tooltip.md) for a hint that is always there.
- [`NothingPopover`](popover.md) for a note about one thing.

## How it is made

`NothingTour(…)`

- `required List<NothingTourStep> steps`: The steps in their order.
- `required int? step`: The number of the current step; null while there is no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or with null when the tour ends.
- `VoidCallback? onFinish`: Called when the last step is finished.
- `VoidCallback? onSkip`: Called when the tour is skipped.
- `required Widget child`: The page.

## Its pieces

`NothingTourStep(…)`: A step of a `NothingTour`: something on the page and a text about it.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it explains; null shows the card in the middle.
- `required Widget title`: The title of the card.
- `Widget? body`: The text of the card.
- `String? semanticLabel`: The name for a screen reader.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the widget the card is at, if it fits there.
- `bool targetInteractive = false`: Whether the widget can be used during this step.

Used with it: [`NothingButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
  Widget build(BuildContext context) => NothingTour(
    steps: [
      NothingTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      NothingTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const NothingTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        NothingButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        NothingButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        NothingButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
