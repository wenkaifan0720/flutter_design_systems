# Tour: `Fluent2Tour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`Fluent2Tooltip`](tooltip.md) for a hint that is always there.
- [`Fluent2Popover`](popover.md) for a note about one thing.

## How it is made

`Fluent2Tour(…)`

- `required List<Fluent2TourStep> steps`: The steps, in order.
- `required int? step`: The index of the step to show, from 0; null shows no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the next step to show, or null when the tour ends.
- `required Widget child`: The screen that the tour is about.
- `VoidCallback? onFinish`: Called when the user finishes the last step.
- `VoidCallback? onSkip`: Called when the user ends the tour early, with Skip or Escape.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2TourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget to point at; null for none.
- `required String title`: The title.
- `required String body`: The text.
- `Widget? media`: A picture above the title.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target to open on; the other side when there is no room.
- `bool targetInteractive = false`: Whether the target can be pressed during the step.

Used with it: [`Fluent2Button`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back goes a step back, and Skip, Escape or Done ends the tour.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
  Widget build(BuildContext context) => Fluent2Tour(
    steps: [
      Fluent2TourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      Fluent2TourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const Fluent2TourStep(
        title: 'All set',
        body: 'Take the tour again from Help at any time.',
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
            Fluent2Button(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            Fluent2Button(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
