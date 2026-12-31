# Tour: `NeumorphicTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`NeumorphicTooltip`](tooltip.md) for a hint that is always there.
- [`NeumorphicPopover`](popover.md) for a note about one thing.

## How it is made

`NeumorphicTour(…)`

- `required List<NeumorphicTourStep> steps`: The steps, in order.
- `required int? step`: The index of the step that shows; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the index of the step to show, or with null when the tour ends.
- `VoidCallback? onFinish`: Called when the tour ends with "Done" on the last step.
- `VoidCallback? onSkip`: Called when the tour ends with "Skip" or Escape.
- `double width = 320`: The largest width of a step.
- `required Widget child`: The page.

## Its pieces

`NeumorphicTourStep(…)`: A step of a `NeumorphicTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget the step points at.
- `required String title`: The title.
- `Widget? description`: A text or any other widget below the title.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target where the step is; the opposite one when there is no space.
- `bool targetInteractive = false`: Whether the target can be pressed while the step shows.

Used with it: [`NeumorphicButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
  Widget build(BuildContext context) => NeumorphicTour(
    steps: [
      NeumorphicTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      NeumorphicTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const NeumorphicTourStep(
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
        NeumorphicButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        NeumorphicButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        NeumorphicButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
