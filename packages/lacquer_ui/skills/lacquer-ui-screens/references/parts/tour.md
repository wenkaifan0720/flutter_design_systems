# Tour: `LacquerTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`LacquerTooltip`](tooltip.md) for a hint that is always there.
- [`LacquerPopover`](popover.md) for a note about one thing.

## How it is made

`LacquerTour(…)`

- `required List<LacquerTourStep> steps`: The steps, in order.
- `required int? step`: The current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the next step, and with null when the tour ends.
- `VoidCallback? onFinish`: Called when the user finishes the last step.
- `VoidCallback? onSkip`: Called when the user skips the rest, also with Escape.
- `double width = 320`: The largest width of a step.
- `required Widget child`: The page.

## Its pieces

`LacquerTourStep(…)`: A step of a `LacquerTour`: the widget it is about, and the text on its card.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about; when null, the card is in the middle.
- `required String title`: The title.
- `Widget? description`: A text or any other widget below the title.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the widget that the card is on, where it has room.
- `bool targetInteractive = false`: Whether the widget can be used during the step.

Used with it: [`LacquerButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
  Widget build(BuildContext context) => LacquerTour(
    steps: [
      LacquerTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      LacquerTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const LacquerTourStep(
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
        LacquerButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        LacquerButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        LacquerButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
