# Tour: `HologramTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`HologramTooltip`](tooltip.md) for a hint that is always there.
- [`HologramPopover`](popover.md) for a note about one thing.

## How it is made

`HologramTour(…)`

- `required List<HologramTourStep> steps`: The steps.
- `required int? step`: The index of the step to show; null for none.
- `required ValueChanged<int?> onStepChanged`: Called with the step to show next, or null when the tour ends.
- `required Widget child`: The page.
- `VoidCallback? onFinish`: Called when the button of the last step is pressed.
- `VoidCallback? onSkip`: Called when the tour is skipped.

## Its pieces

`HologramTourStep(…)`: A step of a `HologramTour`.

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it is about; null puts the step in the middle of the window.
- `required Widget title`: Its title.
- `Widget? body`: The text below the title.
- `String? semanticLabel`: Its label for a screen reader.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the widget where the step is; it takes the other side when there is no room.
- `bool targetInteractive = false`: Whether the widget can be used during the step.

Used with it: [`HologramButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _newTask = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => HologramTour(
    steps: [
      HologramTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by the words in it.'),
      ),
      HologramTourStep(
        target: _newTask,
        title: const Text('New task'),
        body: const Text(
          'Add a task to today; it lands at the top of the list.',
        ),
      ),
      const HologramTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help at any time.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            HologramButton(
              key: _search,
              onPressed: () {},
              child: const Text('Search'),
            ),
            HologramButton(
              key: _newTask,
              onPressed: () {},
              child: const Text('New task'),
            ),
          ],
        ),
        HologramButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
