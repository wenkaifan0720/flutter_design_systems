# Tour: `TermTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`TermTooltip`](tooltip.md) for a hint that is always there.
- [`TermPopover`](popover.md) for a note about one thing.

## How it is made

`TermTour(…)`

- `required List<TermTourStep> steps`: The steps.
- `required int? step`: The current step; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or with null at the end.
- `VoidCallback? onFinish`: Called when "Done" is pressed on the last step, before `onStepChanged`.
- `VoidCallback? onSkip`: Called when the tour is skipped, before `onStepChanged`.
- `double width = 320`: The greatest width of the card.
- `required Widget child`: The page.

## Its pieces

`TermTourStep(…)`: A step of a `TermTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it points at; null shows the card in the middle of the screen.
- `required String title`: The title of the card.
- `Widget? description`: The text of the card.
- `Widget? media`: A picture above the text.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the widget the card is at, if there is room.
- `bool targetInteractive = false`: Whether the widget can be used during the step.

Used with it: [`TermButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
  Widget build(BuildContext context) => TermTour(
    steps: [
      TermTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      TermTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const TermTourStep(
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
        TermButton(key: _search, label: const Text('Search'), onPressed: () {}),
        TermButton(key: _add, label: const Text('New task'), onPressed: () {}),
        TermButton.filled(
          label: const Text('Take the tour'),
          onPressed: () => setState(() => _step = 0),
        ),
      ],
    ),
  );
}
```
